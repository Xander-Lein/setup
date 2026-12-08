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
        $addressRule = @($profile.rules | Where-Object { $_.type -eq 'simple_address_proxy' } | Select-Object -First 1)
        $processRule = @($profile.rules | Where-Object { $_.type -eq 'simple_process_name_proxy' } | Select-Object -First 1)
        $domains = [string[]]@($addressRule.domain)
        ($domains -contains 'x.ai') | Should Be $true
        ($domains -contains 'grok.com') | Should Be $true
        $processes = [string[]]@($processRule.process_name)
        @($processes | Where-Object { $_ -ceq 'node.exe' }).Count | Should Be 0
        @($processes | Where-Object { $_ -ceq 'cursor.exe' }).Count | Should Be 0
        $processes.Count | Should Be 1
        $processes[0] | Should Be 'Cursor.exe'
    }
}