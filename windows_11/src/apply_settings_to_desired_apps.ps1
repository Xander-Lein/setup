#Requires -Version 5.1
param(
    [string]$RepoRoot = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path,
    [switch]$DryRun,
    [switch]$VerboseMode,
    [switch]$NoReboot
)
$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'lib\Test-ThroneCapability.ps1') # Throne capability detection only.
. (Join-Path $PSScriptRoot 'lib\Invoke-SessionSettingsRefresh.ps1')
Write-Host '=== Apply settings to desired apps ===' -ForegroundColor Cyan
$systemPs1 = Join-Path $PSScriptRoot 'modules\configure_system_utilities.ps1'
& $systemPs1 -DryRun:$DryRun -NoReboot:$NoReboot
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
$assocPs1 = Join-Path $PSScriptRoot 'configure-file-associations.ps1'
if ($DryRun) {
    Write-Host '[dry-run] Настроить файловые ассоциации.' -ForegroundColor Yellow
} else {
    & $assocPs1 -RepoRoot $RepoRoot
    if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
}
Invoke-ThroneAutostart
Invoke-SessionSettingsRefresh -RestartExplorer -DryRun:$DryRun
Write-Host 'Готово.' -ForegroundColor Green
exit 0
