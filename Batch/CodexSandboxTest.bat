@echo off
setlocal EnableExtensions DisableDelayedExpansion
rem Execute a PowerShell file read/write/delete probe in a chosen workspace.
rem Run THIS BAT through the Codex shell tool to assess Codex shell access.
rem This script never requests elevation or modifies sandbox settings.

set "PS_EXE=%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe"
set "SCRIPT=%~dp0CodexSandboxTest.ps1"
set "WORKSPACE_ROOT=%CD%"

if /I "%~1"=="/?" goto USAGE
if /I "%~1"=="-h" goto USAGE
if /I "%~1"=="--help" goto USAGE
if not "%~2"=="" goto USAGE
if not "%~1"=="" set "WORKSPACE_ROOT=%~1"

echo ======================================================
echo Codex PowerShell Workspace Write Test
echo ======================================================
echo [WORKSPACE] "%WORKSPACE_ROOT%"
echo [SCRIPT]    "%SCRIPT%"
echo [NOTICE] No administrator elevation or approval is requested.
echo [NOTICE] Run through Codex shell to test Codex shell permissions.
echo.

if not exist "%PS_EXE%" (
    echo [FAIL] Windows PowerShell was not found at "%PS_EXE%".
    endlocal & exit /b 1
)
if not exist "%SCRIPT%" (
    echo [FAIL] CodexSandboxTest.ps1 must be next to this BAT file.
    endlocal & exit /b 1
)

rem Do not override PowerShell execution policy or fall back to a file editor.
"%PS_EXE%" -NoLogo -NoProfile -NonInteractive -File "%SCRIPT%" -WorkspaceRoot "%WORKSPACE_ROOT%"
set "RESULT=%ERRORLEVEL%"
if not "%RESULT%"=="0" (
    echo.
    echo [FAIL] PowerShell probe failed or PowerShell could not initialize.
    echo [INFO] Check the PowerShell error above for details.
    echo [INFO] If PowerShell never started, this BAT cannot diagnose the Codex host's sandbox initializer.
) else (
    echo.
    echo [PASS] PowerShell probe completed with no approval or elevation requested by this BAT.
)
endlocal & exit /b %RESULT%

:USAGE
echo Usage: CodexSandboxTest.bat [WorkspaceRoot]
echo Default WorkspaceRoot: current working directory (%%CD%%).
echo Run via Codex shell tool, not Explorer, to test Codex shell access.
endlocal & exit /b 2
