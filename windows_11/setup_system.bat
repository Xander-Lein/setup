@echo off
setlocal EnableExtensions
chcp 65001 >nul 2>&1

rem Full setup requires an elevated console. Dry-run intentionally remains
rem non-elevated so it can be used for a safe preview.
fltmc >nul 2>&1
if errorlevel 1 (
    echo %* | findstr /I /C:"--dry-run" >nul
    if errorlevel 1 (
        echo.
        echo ERROR: setup_system.bat must be run as Administrator.
        echo Right-click the file and select "Run as administrator".
        if not "%ORCHESTRATOR_NO_PAUSE%"=="1" pause
        exit /b 1
    )
)

cd /d "%~dp0"
set "REPO_ROOT=%CD%"
set "PS_ARGS="
set "GROUP="

:parse_args
if "%~1"=="" goto run
if /I "%~1"=="--dry-run" set "PS_ARGS=%PS_ARGS% -DryRun"
if /I "%~1"=="--verbose" set "PS_ARGS=%PS_ARGS% -VerboseMode"
if /I "%~1"=="--no-reboot" set "PS_ARGS=%PS_ARGS% -NoReboot"
if /I "%~1"=="--group" goto read_group
if /I "%~1"=="--skip-pacman-upgrade" set "PS_ARGS=%PS_ARGS% -SkipPacmanUpgrade"
shift
goto parse_args

:read_group
shift
set "GROUP=%~1"
shift
goto parse_args

:run
if defined GROUP set "PS_ARGS=%PS_ARGS% -Group %GROUP%"
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0src\ensure-ps1-utf8bom.ps1"
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0src\setup_system.ps1" -RepoRoot "%REPO_ROOT%" %PS_ARGS%
if errorlevel 1 goto fail
goto done

:fail
echo.
echo setup_system failed.
if not "%ORCHESTRATOR_NO_PAUSE%"=="1" pause
exit /b 1

:done
if not "%ORCHESTRATOR_NO_PAUSE%"=="1" pause
exit /b 0
