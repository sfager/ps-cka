<#
.SYNOPSIS
    Boot all three CKA lab VMs (control1, worker1, worker2) without re-provisioning.

.DESCRIPTION
    Powers on the existing Vagrant VirtualBox VMs with --no-provision (so a normal
    start never re-runs the prereq shell scripts), then prints the connection guide.

.EXAMPLE
    .\Start-CkaLab.ps1

.NOTES
    Author: Tim Warner | CKA lab (control1, worker1, worker2)
    Run as: PowerShell 7+, from C:\github\ps-cka\src\cka-lab
    Pairs with: Stop-CkaLab.ps1, Get-CkaLabStatus.ps1
#>

#Requires -Version 7.0
. (Join-Path -Path $PSScriptRoot -ChildPath 'lib\CkaLab.ps1')
Initialize-LabEncoding

Write-Step 'Starting CKA lab VMs (no re-provision)'
vagrant up --no-provision

& (Join-Path -Path $PSScriptRoot -ChildPath 'Get-CkaConnectionInfo.ps1')
