#Requires -Version 5.1

Describe 'Throne routing profile ai' {
    BeforeAll {
        . (Join-Path $PSScriptRoot '..\lib\ThroneRoutingProfile.ps1')
        $windowsRoot = (Resolve-Path (Join-Path $PSScriptRoot '..\..')).Path
        $txtPath = Join-Path $windowsRoot 'src\throne\routing-ai.txt'
    }

    It 'ships routing-ai.txt with a throne deep link' {
        Test-Path -LiteralPath $txtPath | Should Be $true
        $link = Get-ThroneRouteDeepLinkFromFile -TxtPath $txtPath
        $link | Should Match '^throne://route/'
    }

    It 'decodes a valid ai profile without node.exe' {
        $profile = Get-ThroneRouteProfileFromFile -TxtPath $txtPath
        $profile.name | Should Be 'ai'
        $profile.default_outbound | Should Be 'direct'
        $profile.kind | Should Be 'throne-route-profile'
        $domains = [string[]]@($profile.rules[0].domain)
        ($domains -contains 'x.ai') | Should Be $true
        ($domains -contains 'grok.com') | Should Be $true
        $processes = [string[]]@($profile.rules[1].process_name)
        ($processes -contains 'node.exe') | Should Be $false
        ($processes -contains 'cursor.exe') | Should Be $false
        $processes | Should Be @('Cursor.exe')
    }
}