@echo off
setlocal

set "SCRIPT_DIR=%~dp0"
for %%I in ("%SCRIPT_DIR%..") do set "PROJECT_ROOT=%%~fI"

where pwsh.exe >nul 2>nul
if %errorlevel%==0 (
    set "PS_EXE=pwsh.exe"
) else (
    set "PS_EXE=powershell.exe"
)

echo Validating workspace:
echo %PROJECT_ROOT%
echo.

"%PS_EXE%" -NoProfile -ExecutionPolicy Bypass -File "%SCRIPT_DIR%validate_workspace.ps1" -Root "%PROJECT_ROOT%"
set "EXIT_CODE=%ERRORLEVEL%"

echo.
if "%EXIT_CODE%"=="0" (
    echo Validation finished successfully.
) else (
    echo Validation failed with exit code %EXIT_CODE%.
)
echo.
pause
exit /b %EXIT_CODE%
