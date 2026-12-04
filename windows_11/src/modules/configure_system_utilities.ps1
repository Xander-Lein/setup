#Requires -Version 5.1
param(
    [switch]$DryRun,
    [switch]$NoReboot
)
$ErrorActionPreference = 'Stop'
function Set-RegistryValueIfNeeded {
    param([Parameter(Mandatory)][string]$Path,[Parameter(Mandatory)][string]$Name,[Parameter(Mandatory)]$Value,[Microsoft.Win32.RegistryValueKind]$Type = [Microsoft.Win32.RegistryValueKind]::String)
    if ($DryRun) { Write-Host "[dry-run] Установить реестровый параметр $Path\$Name = $Value"; return }
    New-Item -Path $Path -Force | Out-Null
    $current = (Get-ItemProperty -Path $Path -Name $Name -ErrorAction SilentlyContinue).$Name
    if ($null -eq $current) { New-ItemProperty -Path $Path -Name $Name -Value $Value -PropertyType $Type.ToString() -Force | Out-Null }
    elseif ($current -ne $Value) { Set-ItemProperty -Path $Path -Name $Name -Value $Value }
}
function Configure-WindowsLanguages {
    Write-Host 'Проверка языков Windows: ru-RU и pl-PL.'
    if ($DryRun) { Write-Host '[dry-run] Настроить русский и польский языки, default input 0419:00000419'; return }
    $get = Get-Command Get-WinUserLanguageList -ErrorAction SilentlyContinue
    $set = Get-Command Set-WinUserLanguageList -ErrorAction SilentlyContinue
    if (-not $get -or -not $set) { Write-Warning 'Командлеты языков Windows недоступны. Настройка пропущена.'; return }
    $languages = New-WinUserLanguageList 'ru-RU'
    $languages.Add('pl-PL')
    Set-WinUserLanguageList $languages -Force
    Set-WinDefaultInputMethodOverride -InputTip '0419:00000419' -ErrorAction SilentlyContinue
    $ui = Get-Command Set-WinUILanguageOverride -ErrorAction SilentlyContinue
    if ($ui) { try { Set-WinUILanguageOverride -Language 'ru-RU' } catch { Write-Warning $_.Exception.Message } }
}

function Configure-WindowsExplorer {
    Write-Host 'Настройка Проводника: без группировки, сортировка по имени по возрастанию.'
    $shellRoot = 'HKCU:\Software\Classes\Local Settings\Software\Microsoft\Windows\Shell'
    $bagsPath = Join-Path $shellRoot 'Bags'
    $bagMruPath = Join-Path $shellRoot 'BagMRU'
    if ($DryRun) {
        Write-Host "[dry-run] Сбросить сохранённые виды Проводника: $bagsPath и $bagMruPath"
    } else {
        Remove-Item -LiteralPath $bagsPath -Recurse -Force -ErrorAction SilentlyContinue
        Remove-Item -LiteralPath $bagMruPath -Recurse -Force -ErrorAction SilentlyContinue
    }

    $shellPath = Join-Path $bagsPath 'AllFolders\Shell'
    Set-RegistryValueIfNeeded -Path $shellPath -Name 'FolderType' -Value 'NotSpecified'
    Set-RegistryValueIfNeeded -Path $shellPath -Name 'GroupBy' -Value 'System.Null'
    Set-RegistryValueIfNeeded -Path $shellPath -Name 'GroupByDirection' -Value 1 -Type DWord
    Set-RegistryValueIfNeeded -Path $shellPath -Name 'SortBy' -Value 'System.ItemNameDisplay'
    Set-RegistryValueIfNeeded -Path $shellPath -Name 'SortDirection' -Value 0 -Type DWord
}

Configure-WindowsLanguages
Configure-WindowsExplorer
if ($NoReboot) { Write-Host 'Перезагрузка ПК отключена параметром NoReboot.' }
