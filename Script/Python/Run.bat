@echo off
setlocal
pushd "%~dp0Source" || exit /b 1
set "PYTHONUTF8=1"
for /f "tokens=2 delims=:" %%C in ('chcp 2^>nul') do (
    for /f "tokens=1" %%P in ("%%C") do set "PYTHONIOENCODING=cp%%P:backslashreplace"
)
py -3 -V >nul 2>&1
if not errorlevel 1 (
    py -3 -B %*
    goto :done
)

for /f "delims=" %%P in ('where.exe python.exe python3.exe 2^>nul') do (
    "%%P" -B -c "import sys; sys.exit(sys.version_info.major != 3)" >nul 2>&1
    if not errorlevel 1 (
        "%%P" -B %*
        goto :done
    )
)

echo Python 3 not found. Install Python 3 or add it to PATH. 1>&2
popd
exit /b 1

:done
set "RESULT=%ERRORLEVEL%"
popd
exit /b %RESULT%
