@echo off
echo.
echo Chatbot Gestion de Projets — Qwen2.5:3b + PostgreSQL
echo =====================================================
echo.

docker --version >nul 2>&1
if errorlevel 1 (
    echo ERREUR: Docker n'est pas installe. Installez Docker Desktop.
    pause
    exit /b 1
)

echo Verification Ollama local...
curl -s http://localhost:11434/api/tags >nul 2>&1
if errorlevel 1 (
    echo ERREUR: Ollama n'est pas demarre. Lancez Ollama depuis le menu demarrer.
    pause
    exit /b 1
)

echo Ollama OK.
echo.

if not exist data mkdir data

echo Demarrage des services Docker...
docker-compose up -d --build

echo.
echo Attente du demarrage...
timeout /t 15 /nobreak

echo.
echo Services disponibles:
echo    Streamlit UI  : http://localhost:8501
echo    Backend API   : http://localhost:8000/docs
echo    Ollama        : http://localhost:11434
echo.
echo Commandes utiles:
echo    Arreter  : docker-compose down
echo    Logs     : docker-compose logs -f
echo    Test     : python test_services.py
echo.
pause
