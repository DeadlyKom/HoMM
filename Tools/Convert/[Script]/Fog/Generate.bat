@echo off
setlocal
call "%~dp0..\..\..\..\Script\Python\Run.bat" Fog.py
set "RESULT=%ERRORLEVEL%"
echo.
pause
exit /b %RESULT%
