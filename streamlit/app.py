import streamlit as st
import pandas as pd
import plotly.express as px
import requests
from datetime import datetime
from sqlalchemy import create_engine

st.set_page_config(page_title="Dashboard KPI Gestion de Projets", layout="wide", page_icon="📊")

# ====================== CSS CHATBOT ======================
st.markdown("""
    <style>
    .user-message {
        background-color: #1565c0;
        color: white;
        padding: 10px 15px;
        border-radius: 18px 18px 4px 18px;
        margin: 6px 0 6px 20%;
        text-align: right;
    }
    .bot-message {
        background-color: #f0f2f6;
        color: #1a1a1a;
        padding: 10px 15px;
        border-radius: 18px 18px 18px 4px;
        margin: 6px 20% 6px 0;
        text-align: left;
    }
    .chat-label { font-size: 0.75rem; color: #888; margin: 2px 4px; }
    </style>
""", unsafe_allow_html=True)

# ====================== CONFIG ======================
API_BASE_URL = "http://backend:8000"

# ====================== CONNEXION DB ======================
DB_URL = "postgresql://admin:admin123@db:5432/gestion_projet"

@st.cache_resource
def get_engine():
    return create_engine(DB_URL)

# ====================== CHARGEMENT DES DONNÉES ======================
@st.cache_data(ttl=30)
def load_data():
    engine = get_engine()
    queries = {
        "projets": "SELECT * FROM projets",
        "phases": "SELECT * FROM phases_projet",
        "taches": "SELECT * FROM taches",
        "membres": "SELECT * FROM membres_projet",
        "jalons": "SELECT * FROM jalons",
        "risques": "SELECT * FROM risques",
        "budget": "SELECT * FROM budget_depenses",
        "utilisateurs": "SELECT * FROM utilisateurs"
    }
    return {name: pd.read_sql(q, engine) for name, q in queries.items()}

data = load_data()

projets = data["projets"]
phases = data["phases"]
taches = data["taches"]
membres = data["membres"]
jalons = data["jalons"]
risques = data["risques"]
budget = data["budget"]
users = data["utilisateurs"]

# ====================== MAPPING CHEF DE PROJET ======================
chef_map = users.set_index('id')['nom'].to_dict()
projets['chef_nom'] = projets['chef_projet_id'].map(chef_map)

# ====================== SESSION STATE CHATBOT ======================
if "chat_messages" not in st.session_state:
    st.session_state.chat_messages = []
if "conversation_id" not in st.session_state:
    st.session_state.conversation_id = datetime.now().strftime("%Y%m%d_%H%M%S")

# ====================== FILTRES SIDEBAR ======================
st.sidebar.header("🔍 Filtres")

phase_options = ["Tous"] + sorted(projets["phase_actuelle"].dropna().unique())
phase_filter = st.sidebar.selectbox("Phase actuelle", phase_options)

chef_list = sorted(projets["chef_nom"].dropna().unique())
chef_filter = st.sidebar.multiselect("Chef de projet", chef_list, default=chef_list)

# ====================== APPLICATION FILTRES ======================
df = projets.copy()

if phase_filter != "Tous":
    df = df[df["phase_actuelle"] == phase_filter]

if chef_filter:
    df = df[df["chef_nom"].isin(chef_filter)]

proj_ids = df["id"].tolist()

# ====================== TITRE ======================
st.title("📊 Dashboard KPI Gestion de Projets PMI")
st.markdown("**Extraction maximale des KPIs** — Mise à jour en temps réel")

# ====================== KPIs GLOBAUX ======================
c1, c2, c3, c4, c5, c6 = st.columns(6)

with c1: st.metric("**Projets**", len(df))
with c2: st.metric("**Budget Total**", f"{df['budget_prevu'].sum():,.0f} MAD")
with c3:
    phases_term = len(phases[(phases["projet_id"].isin(proj_ids)) & (phases["statut"] == "termine")])
    phases_tot = len(phases[phases["projet_id"].isin(proj_ids)])
    st.metric("**Phases Terminées**", f"{phases_term}/{phases_tot}" if phases_tot > 0 else "0")
with c4:
    st.metric("**Tâches Terminées**", len(taches[(taches["projet_id"].isin(proj_ids)) & (taches["statut"] == "termine")]))
with c5:
    st.metric("**Risques Ouverts**", len(risques[(risques["projet_id"].isin(proj_ids)) & (risques["statut"] != "resolu")]))
with c6:
    st.metric("**Jalons Atteints**", len(jalons[(jalons["projet_id"].isin(proj_ids)) & (jalons["atteint"] == True)]))

# ====================== ONGLETS ======================
tab1, tab2, tab3, tab4, tab5, tab6, tab7 = st.tabs([
    "🌍 Globale", "📈 Performance", "💰 Budget",
    "⚠️ Risques & Jalons", "👥 Ressources", "📋 Détails", "🤖 Chatbot IA"
])

with tab1:
    col1, col2 = st.columns(2)
    with col1:
        st.plotly_chart(px.pie(df, names="phase_actuelle", title="Répartition par Phase Actuelle"), use_container_width=True)
    with col2:
        st.plotly_chart(px.bar(df["chef_nom"].value_counts().reset_index(), x="chef_nom", y="count",
                               title="Projets par Chef de Projet"), use_container_width=True)

with tab2:
    st.subheader("Avancement par Projet")
    progress_data = []
    for pid in proj_ids:
        p = phases[phases["projet_id"] == pid]
        if len(p) == 0:
            continue
        pct = (p["statut"] == "termine").mean() * 100
        nom = df[df["id"] == pid]["nom"].iloc[0]
        progress_data.append({"Projet": str(nom)[:40], "Avancement (%)": round(pct, 1)})

    if progress_data:
        df_prog = pd.DataFrame(progress_data)
        st.plotly_chart(px.bar(df_prog, x="Projet", y="Avancement (%)", title="Avancement des Projets"), use_container_width=True)

with tab3:
    st.subheader("Suivi Budgétaire")
    if not budget.empty:
        budg = budget[budget["projet_id"].isin(proj_ids)].groupby("projet_id").sum(numeric_only=True).reset_index()
        budg = budg.merge(df[["id", "nom", "chef_nom"]], left_on="projet_id", right_on="id", how="left")
        budg["% Consommé"] = (budg["montant_reel"] / budg.get("montant_prevu", 1) * 100).round(1).fillna(0)
        st.dataframe(budg[["nom", "chef_nom", "montant_prevu", "montant_reel", "% Consommé"]], use_container_width=True)

with tab4:
    r = risques[risques["projet_id"].isin(proj_ids)]
    if not r.empty:
        st.plotly_chart(px.pie(r, names="probabilite", title="Répartition des Risques"), use_container_width=True)

with tab5:
    charge = taches[taches["projet_id"].isin(proj_ids)].groupby("assigne_a").size().reset_index(name="Tâches")
    charge = charge.merge(users[["id", "nom"]], left_on="assigne_a", right_on="id", how="left")
    st.plotly_chart(px.bar(charge, x="nom", y="Tâches", title="Charge de Travail par Membre"), use_container_width=True)

with tab6:
    if not df.empty:
        selected_proj = st.selectbox("Sélectionner un projet", df["nom"].unique())
        pid = df[df["nom"] == selected_proj]["id"].iloc[0]

        st.subheader("Phases")
        st.dataframe(phases[phases["projet_id"] == pid], use_container_width=True)
        st.subheader("Tâches")
        st.dataframe(taches[taches["projet_id"] == pid], use_container_width=True)

# ====================== ONGLET CHATBOT ======================
with tab7:
    # Vérification statut backend
    def check_backend():
        try:
            r = requests.get(f"{API_BASE_URL}/health", timeout=3)
            return r.status_code == 200
        except:
            return False

    def send_chat(user_message: str, context: str = None):
        """Retourne (bot_response, sql_query)"""
        try:
            payload = {"user_message": user_message, "context": context}
            resp = requests.post(f"{API_BASE_URL}/chat", json=payload, timeout=180)
            if resp.status_code == 200:
                data = resp.json()
                return data["bot_response"], data.get("sql_query")
            else:
                return f"Erreur backend: {resp.text}", None
        except requests.exceptions.Timeout:
            return "Le modèle met trop de temps à répondre. Réessayez.", None
        except requests.exceptions.ConnectionError:
            return "Impossible de joindre le backend. Vérifiez que le service est démarré.", None
        except Exception as e:
            return f"Erreur: {str(e)}", None

    # En-tête chatbot
    col_title, col_status = st.columns([3, 1])
    with col_title:
        st.subheader("🤖 Assistant IA — Gestion de Projets")
        st.caption("Connecté directement aux tables PostgreSQL via Text-to-SQL.")
    with col_status:
        if check_backend():
            st.success("Backend connecté", icon="✅")
        else:
            st.error("Backend hors ligne", icon="❌")

    show_sql = st.toggle("Afficher les requêtes SQL générées", value=False)

    st.divider()

    # Affichage des messages
    chat_area = st.container(height=440)
    with chat_area:
        if not st.session_state.chat_messages:
            st.markdown(
                "<div class='bot-message'>Bonjour ! Je suis connecté à votre base PostgreSQL. Posez-moi n'importe quelle question sur vos projets, budgets, risques ou équipes — je génère le SQL et vous réponds en français.</div>",
                unsafe_allow_html=True
            )
        for msg in st.session_state.chat_messages:
            if msg["role"] == "user":
                st.markdown(
                    f"<div class='chat-label' style='text-align:right'>Vous</div>"
                    f"<div class='user-message'>{msg['content']}</div>",
                    unsafe_allow_html=True
                )
            else:
                st.markdown(
                    f"<div class='chat-label'>🤖 Assistant</div>"
                    f"<div class='bot-message'>{msg['content']}</div>",
                    unsafe_allow_html=True
                )
                if show_sql and msg.get("sql"):
                    with st.expander("🔍 Requête SQL exécutée"):
                        st.code(msg["sql"], language="sql")

    # Zone de saisie
    col_input, col_send, col_clear = st.columns([7, 1, 1])
    with col_input:
        user_input = st.text_input(
            "Message",
            placeholder="Ex: Quels projets ont un budget dépassé ? Qui a le plus de tâches en retard ?",
            label_visibility="collapsed",
            key="chat_input"
        )
    with col_send:
        send_btn = st.button("Envoyer", use_container_width=True, type="primary")
    with col_clear:
        if st.button("Effacer", use_container_width=True):
            st.session_state.chat_messages = []
            st.session_state.conversation_id = datetime.now().strftime("%Y%m%d_%H%M%S")
            st.rerun()

    def run_chat(question: str):
        st.session_state.chat_messages.append({"role": "user", "content": question})
        with st.spinner("Génération SQL + interrogation PostgreSQL..."):
            bot_reply, sql_query = send_chat(question)
        st.session_state.chat_messages.append({"role": "assistant", "content": bot_reply, "sql": sql_query})
        st.rerun()

    if send_btn and user_input.strip():
        run_chat(user_input.strip())

    # Suggestions rapides
    st.markdown("**Suggestions :**")
    sug_cols = st.columns(4)
    suggestions = [
        "Quels projets ont un budget dépassé ?",
        "Liste les tâches non terminées",
        "Quels sont les risques critiques ?",
        "Qui a le plus de tâches assignées ?"
    ]
    for i, sug in enumerate(suggestions):
        with sug_cols[i]:
            if st.button(sug, key=f"sug_{i}", use_container_width=True):
                run_chat(sug)

st.caption("Dashboard KPI Projet — Optimisé pour extraction maximale")
