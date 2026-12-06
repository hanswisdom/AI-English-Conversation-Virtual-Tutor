@echo off
title AI English Tutor - Local Server
cd /d "%~dp0"

rem Prefer the "py" launcher (avoids the Microsoft Store python stub)
set "PY="
where py >nul 2>&1 && set "PY=py"
if not defined PY where python >nul 2>&1 && set "PY=python"
if not defined PY (
  echo Python was not found. Please install Python and check "Add Python to PATH".
  pause
  exit /b 1
)

rem Stop if port 8000 is already in use by another server
netstat -ano | findstr /C:":8000 " | findstr "LISTENING" >nul && (
  echo Port 8000 is already in use. Close the other server window and try again.
  pause
  exit /b 1
)

echo Starting server, please wait...
start /b "" %PY% -m http.server 8000 --bind 127.0.0.1

rem Wait until the server actually responds (up to about 20 seconds)
set /a tries=0
:wait
set /a tries+=1
curl -s -o nul http://localhost:8000/ && goto ready
if %tries% geq 20 goto ready
timeout /t 1 /nobreak >nul
goto wait

:ready
start "" "http://localhost:8000"
echo.
echo Server is running at http://localhost:8000
echo Keep this window open. Close it (or press Ctrl+C) to stop the server.
:hold
timeout /t 3600 >nul
goto hold
