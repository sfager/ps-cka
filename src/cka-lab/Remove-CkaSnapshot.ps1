<#
.SYNOPSIS
    Inventory or remove VirtualBox snapshots across the CKA lab.
#>

#Requires -Version 7.0

[CmdletBinding(SupportsShouldProcess, ConfirmImpact = 'High', DefaultParameterSetName = 'Inventory')]
param(
    [Parameter(ParameterSetName = 'Targeted', Mandatory)]
    [ValidateNotNullOrEmpty()]
    [string[]]$Name,

    [Parameter(ParameterSetName = 'Prune', Mandatory)]
    [switch]$Prune,

    [Parameter(ParameterSetName = 'Targeted')]
    [Parameter(ParameterSetName = 'Prune')]
    [Parameter(ParameterSetName = 'Inventory')]
    [string[]]$Keep = @('pre-cluster', 'm02-pre-upgrade')
)

$ErrorActionPreference = 'Stop'
. (Join-Path -Path $PSScriptRoot -ChildPath 'lib\CkaLab.ps1')
Initialize-LabEncoding

$VMs = Get-CkaLabVMs
$lines = (& vagrant snapshot list 2>&1 | Out-String).Split("`n")
$inventory = foreach ($line in $lines) {
    $snapshotName = $null
    if ($line -match 'Name:\s*(.+?)\s*(?:\(UUID:|$)') {
        $snapshotName = $Matches[1].Trim()
    }
    elseif ($line.Trim() -and $line.Trim() -notmatch '^(==>|Snapshot|No snapshots|Name)' ) {
        $snapshotName = $line.Trim()
    }
    if ($snapshotName) { [pscustomobject]@{ VM = 'environment'; Name = $snapshotName } }
}

if (-not $inventory) {
    Write-Step 'No snapshots found on any lab VM.'
    exit 0
}

$groups = $inventory | Group-Object Name | Sort-Object Name
Write-Step "Snapshot inventory across $($VMs.Count) VMs"
foreach ($g in $groups) {
    $protected = $Keep -contains $g.Name
    $tag = if ($protected) { '[KEEP]  ' } else { '         ' }
    $note = ''
    if ($protected) { Write-Success "  $tag$($g.Name)  x$($g.Count)$note" }
    else { Write-Info "  $tag$($g.Name)  x$($g.Count)$note" }
}

if ($PSCmdlet.ParameterSetName -eq 'Inventory') {
    Write-Step "Read-only inventory. To clean up: .\Remove-CkaSnapshot.ps1 -Prune"
    exit 0
}

$presentNames = $groups.Name
if ($Prune) {
    $targets = $presentNames | Where-Object { $Keep -notcontains $_ }
}
else {
    $targets = @()
    foreach ($n in $Name) {
        if ($Keep -contains $n) { Write-Warn "Skipping '$n' -- protected by -Keep." }
        elseif ($presentNames -notcontains $n) { Write-Warn "Skipping '$n' -- snapshot not found." }
        else { $targets += $n }
    }
}

foreach ($n in $targets) {
    if ($inventory | Where-Object { $_.Name -eq $n }) {
        if ($PSCmdlet.ShouldProcess("CKA environment -> $n", 'Remove VirtualBox snapshot')) {
            & vagrant snapshot delete $n
            if ($LASTEXITCODE -ne 0) { Write-ErrorMsg "Failed to remove '$n'" }
            else { Write-Success "Removed '$n'" }
        }
    }
}
