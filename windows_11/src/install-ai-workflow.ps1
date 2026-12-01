#Requires -Version 5.1
param(
    [string]$RepoRoot = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path,
    [ValidateSet('minimal', 'standard', 'full')]
    [string]$Group = 'standard',
    [switch]$DryRun,
    [switch]$VerboseMode
)

$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'lib\Read-DesiredApps.ps1')

$configPath = Join-Path $RepoRoot 'desired-apps.toml'
$parsed = Read-DesiredApps -TomlPath $configPath -Group $Group

foreach ($workflowId in ($parsed.Workflows.Keys | Sort-Object)) {
    $config = $parsed.Workflows[$workflowId]
    $repository = [string]$config.repository
    $installer = [string]$config.installer
    $branch = if ($config.branch) { [string]$config.branch } else { 'main' }
    if (-not $repository -or -not $installer) {
        Write-Warning "Workflow '$workflowId' missing repository or installer."
        continue
    }

    $cache = Join-Path $env:LOCALAPPDATA "Library\setup\workflow-cache\$workflowId"
    if ($DryRun) {
        Write-Host "[dry-run] ai_workflow: clone/pull $repository ($branch), run $installer" -ForegroundColor Yellow
        continue
    }

    if (Test-Path -LiteralPath (Join-Path $cache '.git')) {
        & git -C $cache pull --ff-only
    } elseif (Test-Path -LiteralPath $cache) {
        throw "Workflow cache exists but is not a Git repository: $cache"
    } else {
        New-Item -ItemType Directory -Path (Split-Path -Parent $cache) -Force | Out-Null
        & git clone --branch $branch "https://github.com/$repository.git" $cache
    }
    if ($LASTEXITCODE -ne 0) {
        throw "Could not update workflow repository '$repository'."
    }

    $installerPath = Join-Path $cache $installer
    if (-not (Test-Path -LiteralPath $installerPath)) {
        throw "Workflow installer not found: $installerPath"
    }

    Write-Host "Installing workflow '$workflowId'..." -ForegroundColor Cyan
    & powershell.exe -NoProfile -ExecutionPolicy Bypass -File $installerPath -RepoUrl "https://github.com/$repository.git" -Branch $branch
    if ($LASTEXITCODE -ne 0) {
        throw "Workflow installer '$workflowId' failed with exit code $LASTEXITCODE."
    }
}

exit 0
