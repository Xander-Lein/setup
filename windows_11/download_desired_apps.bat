@echo off
setlocal
chcp 65001 >nul 2>&1
fltmc >nul 2>&1
if errorlevel 1 (
    echo %* | findstr /I /C:"--dry-run" >nul
    if errorlevel 1 (
        echo.
        echo ERROR: download_desired_apps.bat must be run as Administrator.
        echo Right-click the file and select "Run as administrator".
        if not "%ORCHESTRATOR_NO_PAUSE%"=="1" pause
        exit /b 1
        exit /b 0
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
if /I "%~1"=="--group" goto read_group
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
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0src\download_desired_apps.ps1" -RepoRoot "%REPO_ROOT%" %PS_ARGS%
if errorlevel 1 goto fail
goto done

:fail
echo.
echo download_desired_apps failed.
if not "%ORCHESTRATOR_NO_PAUSE%"=="1" pause
exit /b 1

:done
if not "%ORCHESTRATOR_NO_PAUSE%"=="1" pause
exit /b 0
