@echo off
REM Script pour arrêter tous les services sur Windows

echo.
echo 🛑 Arrêt des services...
docker-compose down

echo ✅ Services arrêtés
echo.
pause
