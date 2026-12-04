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

Configure-WindowsExplorer
if ($NoReboot) { Write-Host 'Перезагрузка ПК отключена параметром NoReboot.' }
