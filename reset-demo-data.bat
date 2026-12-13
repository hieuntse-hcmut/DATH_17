@echo off
setlocal EnableExtensions DisableDelayedExpansion
cd /d "%~dp0"

rem DATH_17 unified demo reset: keeps schema and Flyway history.
rem Sequence: reset, expanded seed, demo passwords, learning/risk scenarios,
rem video materials, video duration corrections (all in ONE mysql session).
rem LOCAL DISPOSABLE DATABASE ONLY. Never run against production.
rem Run only on a disposable local development database.
set "CONTAINER=smart-campus-mysql"
set "DATABASE=smart_campus"
set "ROOT=%~dp0"
set "RESET_SQL=%ROOT%backend\dev-data\reset_data_only.sql"
set "SEED_SQL=%ROOT%backend\dev-data\seed_reset_expanded.sql"
set "PASSWORD_SQL=%ROOT%set-demo-password.sql"
set "SCENARIOS_SQL=%ROOT%backend\dev-data\seed_demo_scenarios_v2.sql"
set "VIDEOS_SQL=%ROOT%backend\dev-data\add_demo_videos.sql"
set "DURATIONS_SQL=%ROOT%backend\dev-data\fix_demo_video_durations.sql"
set "BACKUP_DIR=%USERPROFILE%\DATH17-backups"
set "MERGED_SQL=%TEMP%\dath17-reset-%RANDOM%-%RANDOM%.sql"
set "BACKUP_FILE="

rem Override these variables from the shell if the initialized volume uses other credentials.
if not defined SEED_MYSQL_USER set "SEED_MYSQL_USER=smartcampus"
if not defined SEED_MYSQL_PASSWORD set "SEED_MYSQL_PASSWORD=smartcampus"

echo =============================================================
echo  DATH_17 - UNIFIED DEMO RESET (keep schema and Flyway)
echo =============================================================
echo.

if not exist "%RESET_SQL%" goto :missing
if not exist "%SEED_SQL%" goto :missing
if not exist "%PASSWORD_SQL%" goto :missing
if not exist "%SCENARIOS_SQL%" goto :missing
if not exist "%VIDEOS_SQL%" goto :missing
if not exist "%DURATIONS_SQL%" goto :missing

where docker >nul 2>&1
if errorlevel 1 (
    echo [ERROR] Docker CLI is not available in PATH.
    goto :failed
)

docker info >nul 2>&1
if errorlevel 1 (
    echo [ERROR] Docker engine is not available. Start Docker Desktop.
    goto :failed
)

docker container inspect "%CONTAINER%" >nul 2>&1
if errorlevel 1 (
    echo [ERROR] Container "%CONTAINER%" does not exist.
    echo [INFO] Check with: docker ps -a
    goto :failed
)

set "RUNNING_STATE="
for /f "delims=" %%S in ('docker inspect --format "{{.State.Running}}" "%CONTAINER%" 2^>nul') do set "RUNNING_STATE=%%S"
if /I not "%RUNNING_STATE%"=="true" (
    echo [ERROR] Container "%CONTAINER%" is not running.
    echo [INFO] Start it with: docker start %CONTAINER%
    goto :failed
)

echo [OK] Docker and MySQL container are running.
echo [1/5] Checking database credentials and existing schema...
docker exec -e "MYSQL_PWD=%SEED_MYSQL_PASSWORD%" "%CONTAINER%" mysql --connect-timeout=5 --batch --skip-column-names -u"%SEED_MYSQL_USER%" "%DATABASE%" -e "SELECT COUNT(*) FROM users WHERE username='student01';"
if errorlevel 1 goto :credentials

echo.
echo DANGER: This replaces ALL current application business data in %DATABASE%.
echo Keeps tables, Flyway migrations, and the student01 account ID.
echo Replaces other users, attempts, courses, quizzes, discussions, etc.
echo Rebuilds learning progress, risk warnings, graded attempts and videos.
echo Resets passwords of ALL 8 demo accounts, including student01, to 123456.
echo Uploaded files on disk are NOT backed up or removed by this script.
echo STOP the backend and make a separate backup of uploaded materials.
echo.
set "CONFIRM="
set /p "CONFIRM=Type RESET-DEMO to BACK UP and replace data: "
if /I not "%CONFIRM%"=="RESET-DEMO" goto :cancelled

if not exist "%BACKUP_DIR%" mkdir "%BACKUP_DIR%"
if errorlevel 1 goto :failed
set "BACKUP_FILE=%BACKUP_DIR%\before-reset-%RANDOM%-%RANDOM%.sql"

echo.
echo [2/5] Backing up the MySQL database...
docker exec -e "MYSQL_PWD=%SEED_MYSQL_PASSWORD%" "%CONTAINER%" mysqldump --default-character-set=utf8mb4 --single-transaction --quick --no-tablespaces --set-gtid-purged=OFF -u"%SEED_MYSQL_USER%" "%DATABASE%" > "%BACKUP_FILE%"
if errorlevel 1 goto :backupfailed
if not exist "%BACKUP_FILE%" goto :backupfailed
for %%A in ("%BACKUP_FILE%") do if %%~zA LSS 1024 goto :backupfailed
findstr /C:"CREATE TABLE" "%BACKUP_FILE%" >nul
if errorlevel 1 goto :backupfailed
echo [OK] Backup saved at: %BACKUP_FILE%
echo [IMPORTANT] Retain this backup until the restored demo works.

echo [3/5] Preparing unified reset and seed SQL...
rem Keep all statements in one MySQL session. The expanded seed assigns IDs
rem used by subsequent scenario/video SQL; the order below is mandatory.
copy /b "%RESET_SQL%"+"%SEED_SQL%"+"%PASSWORD_SQL%"+"%SCENARIOS_SQL%"+"%VIDEOS_SQL%"+"%DURATIONS_SQL%" "%MERGED_SQL%" >nul
if errorlevel 1 goto :failed

echo [4/5] Resetting, seeding, setting demo passwords and enriching (do NOT interrupt)...
docker exec -i -e "MYSQL_PWD=%SEED_MYSQL_PASSWORD%" "%CONTAINER%" mysql --default-character-set=utf8mb4 --batch -u"%SEED_MYSQL_USER%" "%DATABASE%" < "%MERGED_SQL%"
if errorlevel 1 goto :sqlfailed

echo [5/5] Verifying core record counts and demo scenarios...
rem A CHECK constraint makes wrong cardinalities fail, rather than printing
rem counts and falsely reporting success.
docker exec -e "MYSQL_PWD=%SEED_MYSQL_PASSWORD%" "%CONTAINER%" mysql --batch -u"%SEED_MYSQL_USER%" "%DATABASE%" -e "SELECT (SELECT COUNT(*) FROM users) AS users, (SELECT COUNT(*) FROM courses) AS courses, (SELECT COUNT(*) FROM chapters) AS chapters, (SELECT COUNT(*) FROM lessons) AS lessons, (SELECT COUNT(*) FROM assessments) AS quizzes, (SELECT COUNT(*) FROM question_bank) AS questions;"
if errorlevel 1 goto :failed

echo.
echo [INFO] Verifying key learning, risk and video scenarios...
docker exec -e "MYSQL_PWD=%SEED_MYSQL_PASSWORD%" "%CONTAINER%" mysql --batch -u"%SEED_MYSQL_USER%" "%DATABASE%" -e "SELECT (SELECT COUNT(*) FROM learning_materials WHERE file_type='VIDEO' AND lesson_id IN (301,304,307,310,319)) AS demo_videos, (SELECT COUNT(*) FROM risk_assessments) AS risk_records, (SELECT COUNT(*) FROM assessment_attempts WHERE status='GRADED') AS graded_attempts, (SELECT COUNT(*) FROM users WHERE username IN ('admin','lecturer01','lecturer02','lecturer03','student01','student02','student03','student04')) AS demo_users;"
if errorlevel 1 goto :failed

echo [SUCCESS] Unified reset and all demo scenarios completed.
echo [INFO] 8 demo accounts use password 123456 (LOCAL ONLY).
echo [INFO] Schema and Flyway history are unchanged.
goto :done

:credentials
echo.
echo [ERROR] MySQL login or schema check failed (not a Docker status error).
echo [INFO] Container is running, but the configured user/password may be wrong.
echo [INFO] Current user: %SEED_MYSQL_USER%
echo [INFO] Set SEED_MYSQL_USER and SEED_MYSQL_PASSWORD in CMD before rerunning.
echo [INFO] Do not share passwords or delete the MySQL volume.
goto :failed

:sqlfailed
echo [ERROR] SQL execution failed; database may now be partially modified.
echo [IMPORTANT] Stop the backend and restore from: %BACKUP_FILE%
goto :failed

:backupfailed
echo [ERROR] Database backup failed or is incomplete. NO reset was started.
echo [INFO] Inspect mysqldump permissions and available disk space.
goto :failed

:missing
echo [ERROR] A required SQL file is missing.
echo [INFO] Required: reset_data_only, seed_reset_expanded,
echo [INFO] seed_demo_scenarios_v2, add_demo_videos,
echo [INFO] fix_demo_video_durations, and set-demo-password.sql.
echo [INFO] Keep the SQL files from the earlier seed patches.
goto :failed

:cancelled
echo [INFO] Cancelled. No data reset.
goto :done

:failed
if exist "%MERGED_SQL%" del "%MERGED_SQL%" >nul 2>&1
echo.
pause
endlocal
exit /b 1

:done
if exist "%MERGED_SQL%" del "%MERGED_SQL%" >nul 2>&1
echo.
pause
endlocal
exit /b 0
