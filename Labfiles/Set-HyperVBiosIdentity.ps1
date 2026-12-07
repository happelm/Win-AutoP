<#
.SYNOPSIS
    Gives a Hyper-V VM a new BIOS serial number and BIOS GUID, so it gets a hardware hash that no Autopilot tenant knows.
.DESCRIPTION
    Lab VMs are cloned. A clone can carry a serial number that was registered for Windows Autopilot in another tenant
    in an earlier course - OOBE then picks up that tenant's profile. Run on the Hyper-V host, the VM must be off.
.EXAMPLE
    PowerShell.exe -ExecutionPolicy Bypass -File .\Set-HyperVBiosIdentity.ps1 -VMName CL3
#>
param(
    [Parameter(Mandatory)][string]$VMName
)

$vm   = Get-WmiObject -Namespace root\virtualization\v2 -Class Msvm_ComputerSystem -Filter "ElementName='$VMName'"
if (-not $vm) { throw "VM '$VMName' not found on this host." }
$vssd = $vm.GetRelated('Msvm_VirtualSystemSettingData') |
        Where-Object { $_.VirtualSystemType -eq 'Microsoft:Hyper-V:System:Realized' }

"Old: $($vssd.BIOSGUID)  $($vssd.BIOSSerialNumber)"
$vssd.BIOSGUID         = '{' + [guid]::NewGuid().ToString().ToUpper() + '}'
$vssd.BIOSSerialNumber = ((1..7 | ForEach-Object { '{0:D4}' -f (Get-Random -Maximum 10000) }) -join '-').Substring(0, 32)

$vsms   = Get-WmiObject -Namespace root\virtualization\v2 -Class Msvm_VirtualSystemManagementService
$result = $vsms.ModifySystemSettings($vssd.GetText(2))
"ReturnValue: $($result.ReturnValue)   (0 = done, 4096 = job started)"
"New: $($vssd.BIOSGUID)  $($vssd.BIOSSerialNumber)"
