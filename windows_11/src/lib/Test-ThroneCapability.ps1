#Requires -Version 5.1
function Get-ThroneCapability {
    $candidates = @(
        (Get-Command Throne.exe -ErrorAction SilentlyContinue | Select-Object -ExpandProperty Source -First 1),
        (Join-Path $env:LOCALAPPDATA 'Programs\Throne\Throne.exe'),
        (Join-Path $env:ProgramFiles 'Throne\Throne.exe')
    ) | Where-Object { $_ -and (Test-Path -LiteralPath $_) }

    if ($candidates.Count -eq 0) {
        $app = Get-AppxPackage -Name '*Throne*' -ErrorAction SilentlyContinue
        if ($app) {
            return [pscustomobject]@{ Installed = $true; Executable = $null; SupportsAutomation = $false }
        }
        return [pscustomobject]@{ Installed = $false; Executable = $null; SupportsAutomation = $false }
    }

    [pscustomobject]@{
        Installed = $true
        Executable = $candidates[0]
        SupportsAutomation = $false
    }
}

function Invoke-ThroneAutostart {
    param([switch]$Enable)
    $capability = Get-ThroneCapability
    if (-not $Enable) {
        Write-Warning 'Throne обнаружен только через безопасную capability detection; автозапуск и переключение профиля/TUN требуют ручного действия пользователя.'
        return
    }
    if (-not $capability.Installed -or -not $capability.SupportsAutomation) {
        Write-Warning 'Надёжный API автозапуска Throne или переключения последнего профиля/TUN не обнаружен. Выполните это вручную.'
        return
    }
    Write-Warning 'Параметры Throne обнаружены, но автоматизация профиля/TUN намеренно не выполняется без явного подтверждения пользователя.'
}
