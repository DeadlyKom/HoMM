@echo off
setlocal
set "PYTHON=%USERPROFILE%\.cache\codex-runtimes\codex-primary-runtime\dependencies\python\python.exe"
if exist "%PYTHON%" goto run
set "PYTHON=python"
py -3 -V >nul 2>&1
if not errorlevel 1 set "PYTHON=py"

:run
if "%PYTHON%"=="py" (
    py -3 -B "%~dp0Fog.py" "%~dp0Hex1-Fog.aseprite" --info
) else (
    "%PYTHON%" -B "%~dp0Fog.py" "%~dp0Hex1-Fog.aseprite" --info
)
set "RESULT=%ERRORLEVEL%"
echo.
pause
exit /b %RESULT%
