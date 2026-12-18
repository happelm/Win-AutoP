<#
.SYNOPSIS
    Lab 6.0: creates the custom profile "CL3 Point-in-time restore" (Recovery CSP) and assigns it to a group.

.DESCRIPTION
    Point-in-time restore isn't in the settings catalog yet, so the profile uses four custom OMA-URI settings
    under ./Vendor/MSFT/Recovery/PointInTimeRestore. An existing profile with the same name is not changed.
    Windows PowerShell 5.1 or PowerShell 7. Needs the module Microsoft.Graph.Authentication.

.EXAMPLE
    PowerShell.exe -ExecutionPolicy Bypass -File .\New-PointInTimeRestoreProfile.ps1
#>
[CmdletBinding()]
param(
    [string]$ProfileName = 'CL3 Point-in-time restore',
    [string]$GroupName   = 'Autopilot-Finance',
    [int]$FrequencyMinutes = 60,
    [int]$RetentionMinutes = 1440,
    [ValidateRange(2048, 51200)][int]$MaxDiskUsageMB = 10240
)

$ErrorActionPreference = 'Stop'

if (-not (Get-Module -ListAvailable -Name Microsoft.Graph.Authentication)) {
    # Windows Server 2019 / PowerShell 5.1: TLS 1.2 and the NuGet provider are needed for the gallery
    [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
    Install-PackageProvider -Name NuGet -MinimumVersion 2.8.5.201 -Scope CurrentUser -Force | Out-Null
    Install-Module -Name Microsoft.Graph.Authentication -Scope CurrentUser -Force
}
Connect-MgGraph -Scopes 'DeviceManagementConfiguration.ReadWrite.All', 'Group.Read.All' -NoWelcome

$group = (Invoke-MgGraphRequest -Method GET -Uri "https://graph.microsoft.com/v1.0/groups?`$filter=displayName eq '$GroupName'&`$select=id,displayName").value
if (@($group).Count -ne 1) { throw "Group '$GroupName' not found (or found more than once)." }

$base = './Vendor/MSFT/Recovery/PointInTimeRestore'
$existing = (Invoke-MgGraphRequest -Method GET -Uri "https://graph.microsoft.com/v1.0/deviceManagement/deviceConfigurations?`$filter=displayName eq '$ProfileName'&`$select=id,displayName").value
if (@($existing).Count -gt 0) {
    Write-Host "Profile '$ProfileName' already exists - not changed." -ForegroundColor Yellow
    $profileId = @($existing)[0].id
}
else {
    $body = @{
        '@odata.type' = '#microsoft.graph.windows10CustomConfiguration'
        displayName   = $ProfileName
        description   = 'Lab 6.0 - point-in-time restore for CL3 (Recovery CSP)'
        omaSettings   = @(
            @{ '@odata.type' = '#microsoft.graph.omaSettingBoolean'; displayName = 'Enable point-in-time restore'; omaUri = "$base/EnablePointInTimeRestore"; value = $true }
            @{ '@odata.type' = '#microsoft.graph.omaSettingInteger'; displayName = 'Restore point frequency (minutes)'; omaUri = "$base/SetRestorePointFrequency"; value = $FrequencyMinutes }
            @{ '@odata.type' = '#microsoft.graph.omaSettingInteger'; displayName = 'Restore point retention (minutes)'; omaUri = "$base/SetRestorePointRetention"; value = $RetentionMinutes }
            @{ '@odata.type' = '#microsoft.graph.omaSettingInteger'; displayName = 'Maximum disk usage (MB)'; omaUri = "$base/SetMaxDiskUsage"; value = $MaxDiskUsageMB }
        )
    }
    $created = Invoke-MgGraphRequest -Method POST -Uri 'https://graph.microsoft.com/v1.0/deviceManagement/deviceConfigurations' -Body ($body | ConvertTo-Json -Depth 5) -ContentType 'application/json'
    $profileId = $created.id
    Write-Host "Created profile '$ProfileName'." -ForegroundColor Green
}

$assign = @{ assignments = @(@{ target = @{ '@odata.type' = '#microsoft.graph.groupAssignmentTarget'; groupId = @($group)[0].id } }) }
Invoke-MgGraphRequest -Method POST -Uri "https://graph.microsoft.com/v1.0/deviceManagement/deviceConfigurations/$profileId/assign" -Body ($assign | ConvertTo-Json -Depth 5) -ContentType 'application/json' | Out-Null
Write-Host "Assigned to '$GroupName'." -ForegroundColor Green
