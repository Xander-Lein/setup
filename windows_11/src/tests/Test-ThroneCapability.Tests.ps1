#Requires -Version 5.1

Describe 'Throne autostart helpers' {
    BeforeAll {
        . (Join-Path $PSScriptRoot '..\lib\Test-ThroneCapability.ps1')
    }

    It 'reports not installed when Throne.exe is missing' {
        Mock Find-ThroneExecutable { return $null }
        Mock Get-AppxPackage { return $null }
        $capability = Get-ThroneCapability
        $capability.Installed | Should Be $false
        $capability.SupportsAutomation | Should Be $false
    }

    It 'supports autostart when Throne.exe is discoverable' {
        Mock Find-ThroneExecutable { return 'C:\Programs\Throne\Throne.exe' }
        $capability = Get-ThroneCapability
        $capability.Installed | Should Be $true
        $capability.SupportsAutomation | Should Be $true
        $capability.Executable | Should Be 'C:\Programs\Throne\Throne.exe'
    }

    It 'starts Throne only when it is not already running' {
        Mock Get-ThroneCapability {
            [pscustomobject]@{
                Installed = $true
                Executable = 'C:\Programs\Throne\Throne.exe'
                SupportsAutomation = $true
            }
        }
        Mock Test-ThroneRunning { return $false }
        Mock Start-Process { }
        Invoke-ThroneAutostart
        Assert-MockCalled Start-Process -Times 1 -Exactly -Scope It
    }

    It 'skips Start-Process when Throne is already running' {
        Mock Get-ThroneCapability {
            [pscustomobject]@{
                Installed = $true
                Executable = 'C:\Programs\Throne\Throne.exe'
                SupportsAutomation = $true
            }
        }
        Mock Test-ThroneRunning { return $true }
        Mock Start-Process { }
        Invoke-ThroneAutostart
        Assert-MockCalled Start-Process -Times 0 -Exactly -Scope It
    }
}