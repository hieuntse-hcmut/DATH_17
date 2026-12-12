@echo off
cd /d "%~dp0"
echo First stop backend and frontend with Ctrl+C in their own windows.
pause
docker compose -f docker-compose.yml stop mysql
pause
