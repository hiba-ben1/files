@echo off
REM Script pour afficher les logs sur Windows

echo.
echo 📊 Logs du chatbot (Ctrl+C pour quitter)
echo.

docker-compose logs -f
