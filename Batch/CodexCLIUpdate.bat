@echo off
setlocal EnableExtensions DisableDelayedExpansion
rem Double-click (no arguments) opens a menu. Explicit arguments are passed through.
rem Keep this BAT beside CodexCLIUpdate.ps1; updates still require PS1 confirmation.
set "PS_EXE=%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe"
set "SCRIPT=%~dp0CodexCLIUpdate.ps1"
set "LAST_RESULT=0"

if not exist "%PS_EXE%" (
    echo [ERROR] Windows PowerShell was not found.
    goto :SetupFailed
)
if not exist "%SCRIPT%" (
    echo [ERROR] CodexCLIUpdate.ps1 was not found next to this BAT file.
    goto :SetupFailed
)

if not "%~1"=="" goto :Direct

:Menu
echo.
echo ==================================================
echo    Codex CLI Stable Maintenance
echo ==================================================
echo   [1] Check installed / latest Stable version
echo   [2] Update Codex CLI (requires confirmation)
echo   [3] Exit
echo ==================================================
choice /C 123 /N /M "Select [1/2/3]: "
set "MENU_CHOICE=%ERRORLEVEL%"
if "%MENU_CHOICE%"=="1" goto :Check
if "%MENU_CHOICE%"=="2" goto :Update
if "%MENU_CHOICE%"=="3" goto :ExitMenu
echo [ERROR] Menu input failed (exit %MENU_CHOICE%). No update was started.
set "LAST_RESULT=1"
goto :AfterAction

:Check
call :RunAction Check
goto :AfterAction

:Update
echo.
echo [WARN] Close all Codex sessions before updating.
echo [INFO] The PowerShell updater will request Y/yes before installation.
call :RunAction Update
goto :AfterAction

:AfterAction
set "LAST_RESULT=%ERRORLEVEL%"
echo.
echo [INFO] Last action exit code: %LAST_RESULT%
echo [INFO] Press any key to return to the menu.
pause >nul
goto :Menu

:ExitMenu
echo [INFO] Codex CLI maintenance menu closed.
endlocal & exit /b %LAST_RESULT%

:Direct
"%PS_EXE%" -NoLogo -NoProfile -ExecutionPolicy Bypass -File "%SCRIPT%" %*
set "RESULT=%ERRORLEVEL%"
endlocal & exit /b %RESULT%

:SetupFailed
if "%~1"=="" pause
endlocal & exit /b 1

:RunAction
"%PS_EXE%" -NoLogo -NoProfile -ExecutionPolicy Bypass -File "%SCRIPT%" -Action %~1
exit /b %ERRORLEVEL%
