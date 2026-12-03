@echo off
setlocal EnableExtensions DisableDelayedExpansion
rem Install the template .codex/config.toml as the current user's Codex default.
rem Usage: double-click this BAT, or run it from Command Prompt.
rem Existing settings are never overwritten without an explicit confirmation.

set "RC=1"
set "DOWNLOADED="
set "STAGE="
set "SOURCE=%~dp0..\.codex\config.toml"
set "SOURCE_DESC=repository checkout"
set "RAW_URL=https://raw.githubusercontent.com/WySong11/Unity-Codex-TemplateMD/main/.codex/config.toml"

if /I "%~1"=="/?" goto USAGE
if /I "%~1"=="/help" goto USAGE
if not "%~1"=="" goto USAGE

if defined CODEX_HOME goto HOME_READY
if not defined USERPROFILE goto NO_HOME
set "CODEX_HOME=%USERPROFILE%\.codex"
:HOME_READY
set "TARGET_DIR=%CODEX_HOME%"
set "TARGET=%TARGET_DIR%\config.toml"

rem Avoid mistaking an unrelated parent directory for this repository.
if not exist "%~dp0..\AGENTS.md" goto DOWNLOAD
if not exist "%~dp0..\Batch\UnityCodexSetup.bat" goto DOWNLOAD
if exist "%SOURCE%" goto SOURCE_READY

:DOWNLOAD
echo [INFO] Complete local repository config was not found.
echo [INFO] Downloading the config from your GitHub main branch...
where curl.exe >nul 2>&1
if errorlevel 1 goto NO_CURL
if not defined TEMP goto NO_TEMP
set "SOURCE=%TEMP%\CodexDefaultConfig_%RANDOM%_%RANDOM%.toml"
set "DOWNLOADED=1"
set "SOURCE_DESC=GitHub main (HTTPS)"
if exist "%SOURCE%" goto TEMP_COLLISION
curl.exe --fail --location --silent --show-error --connect-timeout 10 --max-time 60 --output "%SOURCE%" "%RAW_URL%"
if errorlevel 1 goto DOWNLOAD_FAILED

:SOURCE_READY
if not exist "%SOURCE%" goto SOURCE_MISSING
for %%F in ("%SOURCE%") do if %%~zF LEQ 0 goto SOURCE_EMPTY

echo.
echo === Codex user default config installer ===
echo [SOURCE] %SOURCE_DESC%
echo [FILE]   "%SOURCE%"
echo [TARGET] "%TARGET%"
echo.
echo [NOTE] The template contains PC-specific paths, plugins, and MCP settings.
echo [NOTE] Review the source config if running on a different computer.
echo.

if not exist "%TARGET%" goto INSTALL
fc /b "%SOURCE%" "%TARGET%" >nul 2>&1
if not errorlevel 1 goto ALREADY_INSTALLED

echo [WARNING] An existing Codex config.toml will be replaced.
choice /C YN /N /M "Back up the current config and replace it? [Y/N]: "
if errorlevel 2 goto CANCELLED
if errorlevel 1 goto BACKUP

goto CANCELLED

:BACKUP
set "STAMP="
set "PS_EXE=%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe"
if not exist "%PS_EXE%" goto NO_POWERSHELL
for /f "delims=" %%T in ('powershell.exe -NoLogo -NoProfile -Command "Get-Date -Format yyyyMMdd_HHmmss_fff"') do set "STAMP=%%T"
if not defined STAMP goto STAMP_FAILED
set "BACKUP=%TARGET%.bak.%STAMP%"
if exist "%BACKUP%" goto BACKUP_COLLISION
copy /b /y "%TARGET%" "%BACKUP%" >nul
if errorlevel 1 goto BACKUP_FAILED
fc /b "%TARGET%" "%BACKUP%" >nul 2>&1
if errorlevel 1 goto BACKUP_FAILED
echo [BACKUP] "%BACKUP%"

:INSTALL
if not exist "%TARGET_DIR%\" mkdir "%TARGET_DIR%" >nul 2>&1
if not exist "%TARGET_DIR%\" goto CREATE_DIR_FAILED
set "STAGE=%TARGET%.new.%RANDOM%_%RANDOM%.tmp"
if exist "%STAGE%" goto STAGE_COLLISION
copy /b /y "%SOURCE%" "%STAGE%" >nul
if errorlevel 1 goto STAGE_FAILED
fc /b "%SOURCE%" "%STAGE%" >nul 2>&1
if errorlevel 1 goto STAGE_FAILED
move /y "%STAGE%" "%TARGET%" >nul
if errorlevel 1 goto INSTALL_FAILED
set "STAGE="
fc /b "%SOURCE%" "%TARGET%" >nul 2>&1
if errorlevel 1 goto VERIFY_FAILED

echo.
echo [SUCCESS] Codex user default configuration installed.
echo [TARGET]  "%TARGET%"
echo [NEXT]    Restart Codex CLI, IDE extension, or desktop app.
echo [NEXT]    Project-level .codex/config.toml or CLI flags can override it.
set "RC=0"
goto END

:ALREADY_INSTALLED
echo [OK] The user default config already matches the source exactly.
set "RC=0"
goto END

:CANCELLED
echo [CANCELLED] Existing settings were not changed.
set "RC=2"
goto END

:USAGE
echo Usage: CodexDefaultConfig.bat
echo Copy the repository's .codex\config.toml into CODEX_HOME\config.toml.
echo Without CODEX_HOME, the target is USERPROFILE\.codex\config.toml.
echo If the repository file is missing, download it from the fixed GitHub URL.
set "RC=2"
goto END

:NO_HOME
echo [ERROR] Neither CODEX_HOME nor USERPROFILE is set.
goto END
:NO_CURL
echo [ERROR] curl.exe was not found. Download the full repository ZIP or install curl.
goto END
:NO_TEMP
echo [ERROR] TEMP is not set.
goto END
:TEMP_COLLISION
echo [ERROR] A temporary download file already exists. Try again.
goto END
:DOWNLOAD_FAILED
echo [ERROR] Could not download config.toml. Check your internet access.
goto END
:SOURCE_MISSING
echo [ERROR] Source config.toml does not exist.
goto END
:SOURCE_EMPTY
echo [ERROR] Source config.toml is empty.
goto END
:NO_POWERSHELL
echo [ERROR] Windows PowerShell is needed to generate the backup timestamp.
goto END
:STAMP_FAILED
echo [ERROR] Failed to generate a backup timestamp.
goto END
:BACKUP_COLLISION
echo [ERROR] Backup filename already exists. Nothing was overwritten.
goto END
:BACKUP_FAILED
echo [ERROR] The current config could not be backed up and verified.
goto END
:CREATE_DIR_FAILED
echo [ERROR] Could not create the Codex home directory.
goto END
:STAGE_COLLISION
echo [ERROR] Staging filename already exists. Nothing was overwritten.
goto END
:STAGE_FAILED
echo [ERROR] Could not write or verify the staging file.
goto END
:INSTALL_FAILED
echo [ERROR] Could not replace the target config. Check file permissions.
goto END
:VERIFY_FAILED
echo [ERROR] The installed config does not match the source. Restore the backup.
goto END

:END
if defined STAGE if exist "%STAGE%" del /q "%STAGE%" >nul 2>&1
if defined DOWNLOADED if exist "%SOURCE%" del /q "%SOURCE%" >nul 2>&1
if "%~1"=="" pause
endlocal & exit /b %RC%
