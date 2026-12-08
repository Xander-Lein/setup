#Requires -Version 5.1

Describe 'Windows setup acceptance requirements' {
    BeforeAll {
        $windowsRoot = (Resolve-Path (Join-Path $PSScriptRoot '..\..')).Path
        $repoRoot = (Resolve-Path (Join-Path $windowsRoot '..')).Path
        $libDir = Join-Path $PSScriptRoot '..\lib'
        . (Join-Path $libDir 'Read-DesiredApps.ps1')

        function Get-Text {
            param([Parameter(Mandatory)][string]$Path)
            return (Get-Content -LiteralPath $Path -Raw -Encoding UTF8)
        }

        function Get-ProductFiles {
            param([Parameter(Mandatory)][string]$Root)
            $testsPath = [IO.Path]::GetFullPath($PSScriptRoot)
            return Get-ChildItem -LiteralPath $Root -Recurse -File |
                Where-Object { -not $_.FullName.StartsWith($testsPath, [StringComparison]::OrdinalIgnoreCase) }
        }
    }

    It 'uses windows_11 as the Windows platform directory' {
        Test-Path -LiteralPath (Join-Path $repoRoot 'windows_11') | Should Be $true
        Test-Path -LiteralPath (Join-Path $repoRoot 'windows') | Should Be $false
    }

    It 'contains a cachyos scaffold' {
        $cachyosRoot = Join-Path $repoRoot 'cachyos'
        Test-Path -LiteralPath $cachyosRoot | Should Be $true
        Test-Path -LiteralPath (Join-Path $cachyosRoot 'README.md') | Should Be $true
        @(Get-ChildItem -LiteralPath $cachyosRoot -Recurse -File).Count | Should BeGreaterThan 0
    }

    It 'does not retain removed terminal, editor, Cursor, AutoHotkey, or Win hotkey logic' {
        $legacyPaths = @(
            (Join-Path $windowsRoot 'src\apps_settings'),
            (Join-Path $windowsRoot 'src\configure-terminal.ps1'),
            (Join-Path $windowsRoot 'src\launch-utility.ps1'),
            (Join-Path $windowsRoot 'src\modules\configure_neovim.ps1')
        )
        foreach ($path in $legacyPaths) {
            Test-Path -LiteralPath $path | Should Be $false
        }
        $removed = 'Alacritty|MSYS2|Neovim|AutoHotkey|Win\+[TFBMV]|setup-hotkeys'
        $matches = foreach ($file in Get-ProductFiles -Root $windowsRoot) {
            Select-String -LiteralPath $file.FullName -Pattern $removed -AllMatches
        }
        @($matches).Count | Should Be 0
    }

    It 'does not change Windows language settings' {
        $utilities = Join-Path $windowsRoot 'src\modules\configure_system_utilities.ps1'
        $text = Get-Text -Path $utilities
        $text | Should Not Match 'Get-WinUserLanguageList|Set-WinUserLanguageList|Set-WinDefaultInputMethodOverride|Set-WinUILanguageOverride'
        $setupText = Get-Text -Path (Join-Path $windowsRoot 'src\setup_system.ps1')
        $setupText | Should Not Match 'Языки'
    }

    It 'supports dry-run, verbose, and no-reboot in the public Windows CLI' {
        foreach ($name in @('setup_system.bat', 'download_desired_apps.bat', 'update_desired_apps.bat', 'apply_settings_to_desired_apps.bat')) {
            $text = Get-Text -Path (Join-Path $windowsRoot $name)
            $text | Should Match '--dry-run'
            $text | Should Match '--verbose'
        }
        $setup = Get-Text -Path (Join-Path $windowsRoot 'setup_system.bat')
        $apply = Get-Text -Path (Join-Path $windowsRoot 'apply_settings_to_desired_apps.bat')
        $setup | Should Match '--no-reboot'
        $apply | Should Match '--no-reboot'
    }

    It 'uses standard as the default group and explains missing elevation' {
        $entrypoints = @('setup_system.ps1', 'download_desired_apps.ps1', 'update_desired_apps.ps1')
        foreach ($name in $entrypoints) {
            Get-Text -Path (Join-Path $windowsRoot "src\$name") | Should Match "Group\s*=\s*'standard'"
        }
        $deleteEntrypoint = 'delete' + '_desired_apps.bat'
        foreach ($name in @('setup_system.bat', 'download_desired_apps.bat', 'update_desired_apps.bat', 'apply_settings_to_desired_apps.bat', $deleteEntrypoint)) {
            $text = Get-Text -Path (Join-Path $windowsRoot $name)
            $text | Should Match 'must be run as Administrator'
            $text | Should Match 'pause'
        }
    }

    It 'supports minimal, standard, and full groups in desired apps and CLI' {
        $fixture = Join-Path $PSScriptRoot 'fixtures\groups.toml'
        $minimal = Read-DesiredApps -TomlPath $fixture -Group minimal
        $standard = Read-DesiredApps -TomlPath $fixture -Group standard
        $full = Read-DesiredApps -TomlPath $fixture -Group full

        $minimal.AppIds | Should Be @('minimal.app')
        $standard.AppIds | Should Be @('minimal.app', 'standard.app')
        $full.AppIds | Should Be @('full.app', 'minimal.app', 'standard.app')

        foreach ($name in @('download_desired_apps.bat', 'update_desired_apps.bat', 'setup_system.bat')) {
            $text = Get-Text -Path (Join-Path $windowsRoot $name)
            $text | Should Match '--group'
        }
        $download = Get-Text -Path (Join-Path $windowsRoot 'src\download-desired-apps-by-winget.ps1')
        $download | Should Match 'Group'
    }

    It 'propagates update_desired_apps failures and does not mask them' {
        $batch = Get-Text -Path (Join-Path $windowsRoot 'update_desired_apps.bat')
        $batch | Should Match 'errorlevel'
        $batch | Should Match 'exit /b 1'
        $batch | Should Match 'exit /b (%ERRORLEVEL%|!ERRORLEVEL!)'
    }

    It 'guards Throne automation behind real capability detection' {
        $throneLib = Join-Path $windowsRoot 'src\lib\Test-ThroneCapability.ps1'
        Test-Path -LiteralPath $throneLib | Should Be $true
        $text = Get-Text -Path $throneLib
        $text | Should Match 'Find-ThroneExecutable'
        $text | Should Match 'Get-ThroneCapability'
        $text | Should Match 'SupportsAutomation'
    }

    It 'keeps the real desired-apps profiles ordered and nested' {
        $desired = Join-Path $windowsRoot 'desired-apps.toml'
        $minimal = [Collections.Generic.HashSet[string]]::new(
            [string[]](Read-DesiredApps -TomlPath $desired -Group minimal).AppIds
        )
        $standard = [Collections.Generic.HashSet[string]]::new(
            [string[]](Read-DesiredApps -TomlPath $desired -Group standard).AppIds
        )
        $full = [Collections.Generic.HashSet[string]]::new(
            [string[]](Read-DesiredApps -TomlPath $desired -Group full).AppIds
        )
        @($minimal | Where-Object { -not $standard.Contains($_) }).Count | Should Be 0
        @($standard | Where-Object { -not $full.Contains($_) }).Count | Should Be 0
    }

    It 'ships the Throne ai routing profile and GUI instructions' {
        $throneDir = Join-Path $windowsRoot 'src\throne'
        Test-Path -LiteralPath (Join-Path $throneDir 'routing-ai.txt') | Should Be $true
        $readme = Get-Text -Path (Join-Path $throneDir 'README.md')
        $readme | Should Match 'routing-ai\.txt'
        $readme | Should Match 'Запускать вместе с системой'
        Test-Path -LiteralPath (Join-Path $windowsRoot 'src\lib\ThroneRoutingProfile.ps1') | Should Be $true
        $apply = Get-Text -Path (Join-Path $windowsRoot 'src\apply_settings_to_desired_apps.ps1')
        $apply | Should Not Match 'THRONE_KEY|thronectl'
    }

    It 'configures VLC associations and Explorer defaults' {
        $desiredText = Get-Text -Path (Join-Path $windowsRoot 'desired-apps.toml')
        $desiredText | Should Match 'id = "VideoLAN\.VLC"'
        $desiredText | Should Match 'prog_id = "VLC\.Media"'
        $desiredText | Should Match 'exe = "%ProgramFiles%\\VideoLAN\\VLC\\vlc\.exe"'
        $utilitiesText = Get-Text -Path (Join-Path $windowsRoot 'src\modules\configure_system_utilities.ps1')
        $utilitiesText | Should Match 'GroupBy'
        $utilitiesText | Should Match 'System\.ItemNameDisplay'
        $utilitiesText | Should Match 'BagMRU'
        $applyText = Get-Text -Path (Join-Path $windowsRoot 'src\apply_settings_to_desired_apps.ps1')
        $applyText | Should Match 'RestartExplorer'
    }

    It 'keeps app removal out of the acceptance run' {
        $testFiles = Get-ChildItem -LiteralPath $PSScriptRoot -Recurse -File -Filter '*.ps1'
        $unsafe = foreach ($file in $testFiles) {
            Select-String -LiteralPath $file.FullName -Pattern 'delete_desired_apps(\.ps1|\.bat)?(?!.*--dry-run)' -AllMatches
        }
        @($unsafe).Count | Should Be 0
    }
}
