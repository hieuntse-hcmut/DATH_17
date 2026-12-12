$ErrorActionPreference = 'Stop'
Set-Location $PSScriptRoot

if (!(Test-Path 'docker-compose.yml') -or !(Test-Path 'backend\mvnw.cmd') -or !(Test-Path 'frontend\package.json')) {
    throw 'Extract these files into the DATH_17 project root.'
}
foreach ($command in @('docker', 'java', 'npm.cmd')) {
    if (!(Get-Command $command -ErrorAction SilentlyContinue)) {
        throw "Missing command: $command"
    }
}
docker info --format '{{.ServerVersion}}'
if ($LASTEXITCODE -ne 0) { throw 'Start Docker Desktop and try again.' }

# Keep a stable signing key locally, separate from production secrets.
$keyPath = Join-Path $env:LOCALAPPDATA 'DATH_17-local-jwt.key'
if (!(Test-Path $keyPath)) {
    $bytes = New-Object byte[] 32
    $rng = [System.Security.Cryptography.RandomNumberGenerator]::Create()
    try { $rng.GetBytes($bytes) } finally { $rng.Dispose() }
    [IO.File]::WriteAllText($keyPath, [Convert]::ToBase64String($bytes))
}
$env:JWT_SECRET = [IO.File]::ReadAllText($keyPath).Trim()
$env:DB_URL = 'jdbc:mysql://localhost:3306/smart_campus'
$env:DB_USERNAME = 'smartcampus'
$env:DB_PASSWORD = 'smartcampus'
$env:SPRING_DATASOURCE_URL = $env:DB_URL
$env:SPRING_DATASOURCE_USERNAME = $env:DB_USERNAME
$env:SPRING_DATASOURCE_PASSWORD = $env:DB_PASSWORD
$env:VITE_API_URL = 'http://localhost:8080'
$env:SERVER_PORT = '8080'

foreach ($port in @(8080, 5173)) {
    if (Get-NetTCPConnection -LocalPort $port -State Listen -ErrorAction SilentlyContinue) {
        throw "Port $port is already in use. Stop the previous server first."
    }
}
Write-Host '[1/4] Starting local MySQL...' -ForegroundColor Cyan
docker compose -f docker-compose.yml up -d mysql
if ($LASTEXITCODE -ne 0) { throw 'MySQL startup failed.' }
$ready = $false
for ($i = 0; $i -lt 60; $i++) {
    'SELECT 1;' | docker compose -f docker-compose.yml exec -T -e MYSQL_PWD=smartcampus mysql mysql -h 127.0.0.1 -u smartcampus --database=smart_campus
    if ($LASTEXITCODE -eq 0) { $ready = $true; break }
    Start-Sleep -Seconds 3
}
if (!$ready) { throw 'MySQL not ready. Check docker compose -f docker-compose.yml logs mysql.' }

Write-Host '[2/4] Checking frontend dependencies...' -ForegroundColor Cyan
Push-Location frontend
try {
    if (!(Test-Path 'node_modules\.bin\vite.cmd')) {
        npm.cmd ci
        if ($LASTEXITCODE -ne 0) { throw 'npm ci failed.' }
    }
} finally { Pop-Location }

Write-Host '[3/4] Starting backend...' -ForegroundColor Cyan
$backend = Start-Process powershell.exe -WorkingDirectory "$PSScriptRoot\backend" -ArgumentList '-NoExit', '-Command', '.\mvnw.cmd spring-boot:run' -PassThru
$ready = $false
for ($i = 0; $i -lt 100; $i++) {
    try {
        $response = Invoke-WebRequest -Uri 'http://localhost:8080/api/health' -UseBasicParsing -TimeoutSec 3
        if ($response.StatusCode -eq 200) { $ready = $true; break }
    } catch { }
    if ($backend.HasExited) { break }
    Start-Sleep -Seconds 3
}
if (!$ready) { throw 'Backend health check failed. Read the backend terminal.' }

Write-Host '[4/4] Starting frontend...' -ForegroundColor Cyan
Start-Process powershell.exe -WorkingDirectory "$PSScriptRoot\frontend" -ArgumentList '-NoExit', '-Command', 'npm.cmd run dev -- --port 5173 --strictPort'
$ready = $false
for ($i = 0; $i -lt 40; $i++) {
    try {
        $response = Invoke-WebRequest -Uri 'http://localhost:5173' -UseBasicParsing -TimeoutSec 3
        if ($response.StatusCode -eq 200) { $ready = $true; break }
    } catch { }
    Start-Sleep -Seconds 2
}
if (!$ready) { throw 'Frontend not ready. Read the frontend terminal.' }
Start-Process 'http://localhost:5173'
Write-Host 'Ready: http://localhost:5173' -ForegroundColor Green
