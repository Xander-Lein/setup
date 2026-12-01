#Requires -Version 5.1
Describe 'Read-DesiredApps' {
    BeforeAll {
        $libDir = Join-Path (Join-Path $PSScriptRoot '..') 'lib'
        . (Join-Path $libDir 'Read-DesiredApps.ps1')
        $fixtures = Join-Path $PSScriptRoot 'fixtures'
    }

    It 'parses legacy winget-only config' {
        $path = Join-Path $fixtures 'winget-only.toml'
        $cfg = Read-DesiredApps -TomlPath $path

        $cfg.AppIds | Should Be @('7zip.7zip')
        $cfg.Winget.accept_source_agreements | Should Be $true
        $cfg.GitHubApps.Count | Should Be 0
        $cfg.Associations.Count | Should Be 0
    }

    It 'parses github apps in desired-apps' {
        $path = Join-Path $fixtures 'full-apps.toml'
        $cfg = Read-DesiredApps -TomlPath $path

        $cfg.GitHubApps.ContainsKey('widno') | Should Be $true
        $cfg.Associations.Count | Should Be 0
    }

    It 'parses associations in settings file' {
        $path = Join-Path $fixtures 'settings-only.toml'
        $cfg = Read-DesiredApps -TomlPath $path

        $cfg.Associations.ContainsKey('widno_photos') | Should Be $true
        @($cfg.Associations['widno_photos'].extensions) | Should Be @('.jpg', '.png')
    }

    It 'parses app records, groups, and nested settings' {
        $path = Join-Path $fixtures 'app-records.toml'
        $cfg = Read-DesiredApps -TomlPath $path -Group full

        $cfg.AppIds | Should Be @('Git.Git')
        $cfg.Apps.Count | Should Be 3
        ($cfg.Apps | Where-Object id -eq 'Git.Git').description | Should Be 'Git — контроль версий.'
        $cfg.GitHubApps['widno'].repo | Should Be 'Xander-Lein/widno'
        $cfg.Associations['widno_photos'].prog_id | Should Be 'Widno.Image'
        @($cfg.Associations['widno_photos'].extensions) | Should Be @('.jpg', '.png')
    }

    It 'returns workflow records separately from installable app ids' {
        $path = Join-Path $fixtures 'app-records.toml'
        $cfg = Read-DesiredApps -TomlPath $path -Group minimal

        $cfg.AppIds | Should Be @('Git.Git')
        $cfg.Workflows['ai_workflow'].repository | Should Be 'Xander-Lein/ai_workflow'
    }
}
