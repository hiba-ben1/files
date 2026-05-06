from fastapi import FastAPI, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel
from typing import List, Optional
import requests
import json
import re
import sqlite3
import psycopg2
import psycopg2.extras
from contextlib import contextmanager
from datetime import datetime
import os

app = FastAPI(title="Chatbot API with Ollama + PostgreSQL")

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# ====================== CONFIG ======================
OLLAMA_BASE_URL = os.getenv("OLLAMA_URL", "http://host.docker.internal:11434")
MODEL_NAME = os.getenv("OLLAMA_MODEL", "qwen2.5:3b")

DATABASE_URL = os.getenv("DATABASE_URL", "postgresql://admin:admin123@db:5432/gestion_projet")
SQLITE_PATH = "/data/chatbot.db"


# ====================== MODÈLES PYDANTIC ======================
class Message(BaseModel):
    user_message: str
    context: Optional[str] = None


class ChatResponse(BaseModel):
    user_message: str
    bot_response: str
    sql_query: Optional[str] = None
    timestamp: str
    conversation_id: str


# ====================== CONNEXION SQLITE (historique chat) ======================
@contextmanager
def get_sqlite():
    conn = sqlite3.connect(SQLITE_PATH)
    conn.row_factory = sqlite3.Row
    try:
        yield conn
        conn.commit()
    finally:
        conn.close()


def init_sqlite():
    with get_sqlite() as conn:
        c = conn.cursor()
        c.execute("""
            CREATE TABLE IF NOT EXISTS conversations (
                id TEXT PRIMARY KEY,
                created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
            )
        """)
        c.execute("""
            CREATE TABLE IF NOT EXISTS messages (
                id INTEGER PRIMARY KEY AUTOINCREMENT,
                conversation_id TEXT,
                user_message TEXT,
                bot_response TEXT,
                sql_query TEXT,
                timestamp TIMESTAMP DEFAULT CURRENT_TIMESTAMP
            )
        """)
        conn.commit()


# ====================== CONNEXION POSTGRESQL ======================
def get_pg_connection():
    return psycopg2.connect(DATABASE_URL)


def get_pg_schema() -> str:
    """Récupère le schéma complet depuis PostgreSQL pour le contexte Ollama."""
    try:
        conn = get_pg_connection()
        cur = conn.cursor()

        # Récupérer toutes les tables et colonnes du schéma public
        cur.execute("""
            SELECT
                c.table_name,
                c.column_name,
                c.data_type,
                c.is_nullable,
                CASE WHEN pk.column_name IS NOT NULL THEN 'PK' ELSE '' END as key_type
            FROM information_schema.columns c
            LEFT JOIN (
                SELECT kcu.table_name, kcu.column_name
                FROM information_schema.table_constraints tc
                JOIN information_schema.key_column_usage kcu
                    ON tc.constraint_name = kcu.constraint_name
                WHERE tc.constraint_type = 'PRIMARY KEY'
                  AND tc.table_schema = 'public'
            ) pk ON c.table_name = pk.table_name AND c.column_name = pk.column_name
            WHERE c.table_schema = 'public'
            ORDER BY c.table_name, c.ordinal_position
        """)
        rows = cur.fetchall()
        cur.close()
        conn.close()

        # Formater le schéma par table
        tables = {}
        for table, col, dtype, nullable, key in rows:
            if table not in tables:
                tables[table] = []
            flag = f" [{key}]" if key else ""
            null_flag = " NOT NULL" if nullable == "NO" else ""
            tables[table].append(f"  - {col}: {dtype}{flag}{null_flag}")

        schema_lines = ["Schéma de la base de données PostgreSQL (gestion_projet):\n"]
        for table, cols in tables.items():
            schema_lines.append(f"TABLE {table}:")
            schema_lines.extend(cols)
            schema_lines.append("")

        return "\n".join(schema_lines)

    except Exception as e:
        return f"(Schéma indisponible: {e})"


def execute_sql(sql: str):
    """Exécute une requête SELECT sur PostgreSQL et retourne les résultats."""
    # Sécurité : uniquement les SELECT
    clean = sql.strip().lstrip(";").strip()
    if not re.match(r"^\s*SELECT\b", clean, re.IGNORECASE):
        raise ValueError("Seules les requêtes SELECT sont autorisées.")

    conn = get_pg_connection()
    try:
        cur = conn.cursor(cursor_factory=psycopg2.extras.RealDictCursor)
        cur.execute(clean)
        rows = cur.fetchmany(50)  # max 50 lignes pour rester dans le contexte
        columns = [desc[0] for desc in cur.description] if cur.description else []
        cur.close()
        return rows, columns
    finally:
        conn.close()


# ====================== OLLAMA ======================
def call_ollama(prompt: str, temperature: float = 0.3) -> str:
    try:
        response = requests.post(
            f"{OLLAMA_BASE_URL}/api/generate",
            json={"model": MODEL_NAME, "prompt": prompt, "stream": False, "temperature": temperature},
            timeout=120
        )
        response.raise_for_status()
        return response.json().get("response", "").strip()
    except requests.exceptions.RequestException as e:
        raise HTTPException(status_code=500, detail=f"Erreur Ollama: {str(e)}")


def extract_sql(text: str) -> Optional[str]:
    """Extrait la requête SQL du texte retourné par Ollama."""
    # Cherche un bloc ```sql ... ```
    match = re.search(r"```sql\s*(.*?)```", text, re.DOTALL | re.IGNORECASE)
    if match:
        return match.group(1).strip()
    # Cherche un bloc ``` ... ```
    match = re.search(r"```(.*?)```", text, re.DOTALL)
    if match:
        return match.group(1).strip()
    # Cherche une ligne commençant par SELECT
    match = re.search(r"(SELECT\b.*?;)", text, re.DOTALL | re.IGNORECASE)
    if match:
        return match.group(1).strip()
    return None


# ====================== DÉMARRAGE ======================
@app.on_event("startup")
async def startup_event():
    os.makedirs(os.path.dirname(SQLITE_PATH), exist_ok=True)
    init_sqlite()


# ====================== ENDPOINTS ======================
@app.get("/health")
async def health_check():
    return {"status": "ok"}


@app.post("/chat")
async def chat(message: Message) -> ChatResponse:
    schema = get_pg_schema()
    conversation_id = datetime.now().strftime("%Y%m%d_%H%M%S_%f")
    sql_used = None

    # ── Étape 1 : Ollama génère une requête SQL ──────────────────────────────
    sql_prompt = f"""Tu es un expert SQL PostgreSQL pour une base de gestion de projets PMI.

{schema}

RÈGLES STRICTES:
- Génère UNIQUEMENT une requête SELECT valide PostgreSQL
- Pas d'INSERT, UPDATE, DELETE, DROP
- Utilise des JOIN si nécessaire
- Entoure la requête dans un bloc ```sql ... ```
- Si la question ne nécessite pas de SQL (salutation, question générale), réponds seulement: NO_SQL

Question de l'utilisateur: {message.user_message}

Requête SQL:"""

    sql_raw = call_ollama(sql_prompt, temperature=0.1)
    sql_query = extract_sql(sql_raw)

    # ── Étape 2 : Exécuter le SQL sur PostgreSQL ─────────────────────────────
    sql_results_text = ""
    if sql_query and "NO_SQL" not in sql_raw.upper():
        try:
            rows, columns = execute_sql(sql_query)
            sql_used = sql_query
            if rows:
                # Formater les résultats en tableau texte
                result_lines = [" | ".join(columns)]
                result_lines.append("-" * 60)
                for row in rows:
                    result_lines.append(" | ".join(str(v) if v is not None else "NULL" for v in row.values()))
                sql_results_text = f"\nRésultats SQL ({len(rows)} lignes):\n" + "\n".join(result_lines)
            else:
                sql_results_text = "\nLa requête SQL n'a retourné aucun résultat."
        except ValueError as e:
            sql_results_text = f"\nRequête bloquée pour sécurité: {e}"
        except Exception as e:
            sql_results_text = f"\nErreur lors de l'exécution SQL: {e}"

    # ── Étape 3 : Ollama formule la réponse finale ───────────────────────────
    answer_prompt = f"""Tu es un assistant expert en gestion de projets PMI. Réponds en français de manière claire et concise.

Question: {message.user_message}
{sql_results_text if sql_results_text else ""}
{f"Contexte supplémentaire: {message.context}" if message.context else ""}

Formule une réponse naturelle et utile basée sur les données ci-dessus. Si des données chiffrées sont disponibles, mets-les en avant.
Réponse:"""

    bot_response = call_ollama(answer_prompt, temperature=0.7)

    # ── Sauvegarder dans SQLite ──────────────────────────────────────────────
    with get_sqlite() as conn:
        c = conn.cursor()
        c.execute("INSERT OR IGNORE INTO conversations (id) VALUES (?)", (conversation_id,))
        c.execute(
            "INSERT INTO messages (conversation_id, user_message, bot_response, sql_query) VALUES (?, ?, ?, ?)",
            (conversation_id, message.user_message, bot_response, sql_used)
        )

    return ChatResponse(
        user_message=message.user_message,
        bot_response=bot_response,
        sql_query=sql_used,
        timestamp=datetime.now().isoformat(),
        conversation_id=conversation_id
    )


@app.get("/history/{conversation_id}")
async def get_conversation_history(conversation_id: str) -> List[dict]:
    with get_sqlite() as conn:
        c = conn.cursor()
        c.execute(
            "SELECT user_message, bot_response, sql_query, timestamp FROM messages WHERE conversation_id = ? ORDER BY timestamp ASC",
            (conversation_id,)
        )
        return [{"user": r[0], "bot": r[1], "sql": r[2], "timestamp": r[3]} for r in c.fetchall()]


@app.get("/schema")
async def get_schema():
    """Retourne le schéma PostgreSQL (utile pour debug)."""
    return {"schema": get_pg_schema()}


@app.get("/ollama/models")
async def get_ollama_models():
    try:
        r = requests.get(f"{OLLAMA_BASE_URL}/api/tags", timeout=10)
        r.raise_for_status()
        return r.json()
    except requests.exceptions.RequestException as e:
        raise HTTPException(status_code=500, detail=f"Erreur Ollama: {str(e)}")


if __name__ == "__main__":
    import uvicorn
    uvicorn.run(app, host="0.0.0.0", port=8000)
