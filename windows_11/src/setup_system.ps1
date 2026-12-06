#Requires -Version 5.1
param(
    [string]$RepoRoot = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path,
    [ValidateSet('minimal', 'standard', 'full')][string]$Group = 'standard',
    [switch]$DryRun,
    [switch]$VerboseMode,
    [switch]$NoReboot
)
$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'lib\SetupRuntime.ps1')
function Invoke-SetupStep { param([string]$Name,[string]$ScriptPath,[hashtable]$Arguments=@{}); Write-Host "`n=== $Name ===" -ForegroundColor Cyan; & $ScriptPath @Arguments; if ($LASTEXITCODE -ne 0) { throw "$Name завершился с кодом $LASTEXITCODE" } }
$runtime = $null
try {
    $runtime = New-SetupRuntime -LogName 'setup-system' -VerboseMode:$VerboseMode
    $download = Join-Path $PSScriptRoot 'download_desired_apps.ps1'
    Invoke-SetupStep -Name 'Приложения' -ScriptPath $download -Arguments @{ RepoRoot=$RepoRoot; Group=$Group; DryRun=$DryRun; VerboseMode=$VerboseMode }
    $apply = Join-Path $PSScriptRoot 'apply_settings_to_desired_apps.ps1'
    Invoke-SetupStep -Name 'Ассоциации и Explorer' -ScriptPath $apply -Arguments @{ RepoRoot=$RepoRoot; DryRun=$DryRun; VerboseMode=$VerboseMode; NoReboot=$NoReboot }
    Write-Host "`nПолная настройка Windows завершена." -ForegroundColor Green
    exit 0
} catch { Write-Error $_; exit 1 } finally { if ($runtime) { Stop-SetupRuntime } }
