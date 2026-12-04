@echo off
setlocal EnableExtensions DisableDelayedExpansion
rem Unity CLI stable maintenance. Check is the default; Update needs explicit consent.
rem BAT and PS1 must stay together in the repository Batch directory.
set "PS_EXE=%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe"
set "SCRIPT=%~dp0UnityCLIUpdate.ps1"
if not exist "%PS_EXE%" (
    echo ERROR: Windows PowerShell was not found.
    exit /b 1
)
if not exist "%SCRIPT%" (
    echo ERROR: UnityCLIUpdate.ps1 was not found next to this BAT file.
    exit /b 1
)
"%PS_EXE%" -NoLogo -NoProfile -ExecutionPolicy Bypass -File "%SCRIPT%" %*
set "RESULT=%ERRORLEVEL%"
if "%~1"=="" pause
endlocal & exit /b %RESULT%
