@echo off
setlocal
cd /d "%~dp0"
echo Import demo data into local smart-campus-mysql only.
choice /C YN /M "Continue"
if errorlevel 2 exit /b 0
docker exec -i -e MYSQL_PWD=smartcampus smart-campus-mysql mysql --default-character-set=utf8mb4 --batch -usmartcampus smart_campus < "%~dp0seed-local.sql"
if errorlevel 1 (
    echo Seed failed. Read the SQL error above. Do not use --force.
    pause
    exit /b 1
)
echo Seed completed.
pause
