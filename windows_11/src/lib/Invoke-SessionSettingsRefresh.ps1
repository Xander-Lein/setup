#Requires -Version 5.1
function Invoke-SessionSettingsRefresh {
    param(
        [switch]$RestartExplorer,
        [switch]$DryRun
    )

    if ($DryRun) {
        Write-Host '[dry-run] Обновить оболочку Windows.' -ForegroundColor Yellow
        return
    }
    if ($RestartExplorer) {
        Get-Process explorer -ErrorAction SilentlyContinue | Stop-Process -Force
        Start-Process explorer.exe
    }
}
