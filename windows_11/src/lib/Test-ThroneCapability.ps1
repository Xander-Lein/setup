#Requires -Version 5.1
function Find-ThroneExecutable {
    $fromCommand = Get-Command Throne.exe -ErrorAction SilentlyContinue | Select-Object -ExpandProperty Source -First 1
    if ($fromCommand -and (Test-Path -LiteralPath $fromCommand)) {
        return $fromCommand
    }

    $staticPaths = @(
        (Join-Path $env:LOCALAPPDATA 'Programs\Throne\Throne.exe'),
        (Join-Path $env:ProgramFiles 'Throne\Throne.exe'),
        (Join-Path ${env:ProgramFiles(x86)} 'Throne\Throne.exe')
    ) | Where-Object { $_ }

    foreach ($candidate in $staticPaths) {
        if (Test-Path -LiteralPath $candidate) { return $candidate }
    }

    $uninstallRoots = @(
        'HKLM:\Software\Microsoft\Windows\CurrentVersion\Uninstall\*',
        'HKLM:\Software\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*',
        'HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\*'
    )
    foreach ($root in $uninstallRoots) {
        $fromRegistry = Get-ItemProperty $root -ErrorAction SilentlyContinue |
            Where-Object { $_.DisplayName -like '*Throne*' -and $_.InstallLocation } |
            ForEach-Object {
                $exe = Join-Path $_.InstallLocation.TrimEnd('\') 'Throne.exe'
                if (Test-Path -LiteralPath $exe) { $exe }
            } |
            Select-Object -First 1
        if ($fromRegistry) { return $fromRegistry }
    }

    return $null
}

function Get-ThroneCapability {
    $executable = Find-ThroneExecutable
    if ($executable) {
        return [pscustomobject]@{
            Installed = $true
            Executable = $executable
            SupportsAutomation = $true
        }
    }

    $app = Get-AppxPackage -Name '*Throne*' -ErrorAction SilentlyContinue | Select-Object -First 1
    if ($app) {
        return [pscustomobject]@{
            Installed = $true
            Executable = $null
            SupportsAutomation = $false
        }
    }

    [pscustomobject]@{
        Installed = $false
        Executable = $null
        SupportsAutomation = $false
    }
}

function Test-ThroneRunning {
    return [bool](Get-Process -Name Throne -ErrorAction SilentlyContinue)
}

function Invoke-ThroneAutostart {
    param([switch]$DryRun)
    $capability = Get-ThroneCapability
    if (-not $capability.Installed) {
        Write-Host 'Throne не установлен; автозапуск пропущен.'
        return
    }
    if (-not $capability.Executable) {
        Write-Warning 'Throne установлен, но путь к Throne.exe не найден. Запустите приложение вручную.'
        return
    }
    if (Test-ThroneRunning) {
        Write-Host 'Throne уже запущен.'
        return
    }
    if ($DryRun) {
        Write-Host "[dry-run] Запустить Throne: $($capability.Executable)" -ForegroundColor Yellow
        return
    }
    Write-Host "Запуск Throne: $($capability.Executable)"
    Start-Process -FilePath $capability.Executable
}