<#
.SYNOPSIS
    Lab 10.1: builds the Win32 app "Smart Agent", uploads it to Intune, assigns it as required to a device group
    and adds it to the blocking apps of an Enrollment Status Page.

.DESCRIPTION
    Runs on the lab host. Downloads IntuneWinAppUtil.exe (Microsoft Win32 Content Prep Tool) from GitHub,
    packages a small install script, and uploads the package with Microsoft Graph (beta):
    win32LobApp -> contentVersions -> files -> Azure Storage blocks -> commit.
    An existing app with the same name is not changed; it is only assigned and added to the ESP again.
    Windows PowerShell 5.1 or PowerShell 7. Needs the module Microsoft.Graph.Authentication.

.EXAMPLE
    PowerShell.exe -ExecutionPolicy Bypass -File .\New-SmartAgentApp.ps1
#>
[CmdletBinding()]
param(
    [string]$AppName   = 'Smart Agent',
    [string]$GroupName = 'Autopilot-Finance',
    [string]$EspName   = 'ESP-Finance',
    [string]$WorkFolder = 'C:\Win-AutoP\SmartAgent'
)

$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
[Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
$graph = 'https://graph.microsoft.com/beta'

function Invoke-Graph {
    param([string]$Method, [string]$Uri, $Body)
    if ($null -ne $Body) {
        Invoke-MgGraphRequest -Method $Method -Uri $Uri -Body ($Body | ConvertTo-Json -Depth 10) -ContentType 'application/json'
    }
    else {
        Invoke-MgGraphRequest -Method $Method -Uri $Uri
    }
}

function Wait-FileState {
    param([string]$Uri, [string]$Success)
    for ($i = 0; $i -lt 60; $i++) {
        $file = Invoke-Graph -Method GET -Uri $Uri
        if ($file.uploadState -eq $Success) { return $file }
        if ($file.uploadState -like '*Failed*' -or $file.uploadState -like '*TimedOut*') { throw ('Upload state: ' + $file.uploadState) }
        Start-Sleep -Seconds 5
    }
    throw ('Timeout waiting for upload state ' + $Success)
}

# --- Graph ---------------------------------------------------------------
if (-not (Get-Module -ListAvailable -Name Microsoft.Graph.Authentication)) {
    Install-Module -Name Microsoft.Graph.Authentication -Scope CurrentUser -Force
}
Connect-MgGraph -Scopes 'DeviceManagementApps.ReadWrite.All', 'DeviceManagementServiceConfig.ReadWrite.All', 'Group.Read.All' -NoWelcome

$group = (Invoke-Graph -Method GET -Uri ("https://graph.microsoft.com/v1.0/groups?`$filter=displayName eq '{0}'&`$select=id,displayName" -f $GroupName)).value
if (@($group).Count -ne 1) { throw ("Group '{0}' not found (or found more than once)." -f $GroupName) }
$groupId = @($group)[0].id

$esp = @((Invoke-Graph -Method GET -Uri "$graph/deviceManagement/deviceEnrollmentConfigurations").value |
    Where-Object { $_.'@odata.type' -eq '#microsoft.graph.windows10EnrollmentCompletionPageConfiguration' -and $_.displayName -eq $EspName })
if ($esp.Count -ne 1) { throw ("Enrollment Status Page '{0}' not found." -f $EspName) }
$esp = $esp[0]

# --- App -------------------------------------------------------------------
$existing = @((Invoke-Graph -Method GET -Uri ("$graph/deviceAppManagement/mobileApps?`$filter=displayName eq '{0}'" -f $AppName)).value |
    Where-Object { $_.'@odata.type' -eq '#microsoft.graph.win32LobApp' })

if ($existing.Count -gt 0) {
    $appId = $existing[0].id
    Write-Host ("App '{0}' already exists - not changed." -f $AppName) -ForegroundColor Yellow
}
else {
    # Source folder with the install script
    $source = Join-Path $WorkFolder 'Source'
    $output = Join-Path $WorkFolder 'Output'
    New-Item -Path $source, $output -ItemType Directory -Force | Out-Null
    @'
# Smart Agent - lab app (Lab 10.1)
$folder = Join-Path $env:ProgramData 'Smart\Agent'
New-Item -Path $folder -ItemType Directory -Force | Out-Null
Set-Content -Path (Join-Path $folder 'agent.txt') -Value ('Smart Agent installed ' + (Get-Date -Format s))
exit 0
'@ | Set-Content -Path (Join-Path $source 'Install-SmartAgent.ps1') -Encoding ASCII

    # Package with IntuneWinAppUtil
    $tool = Join-Path $WorkFolder 'IntuneWinAppUtil.exe'
    if (-not (Test-Path $tool)) {
        Invoke-WebRequest -Uri 'https://raw.githubusercontent.com/microsoft/Microsoft-Win32-Content-Prep-Tool/master/IntuneWinAppUtil.exe' -OutFile $tool -UseBasicParsing
    }
    Get-ChildItem -Path $output -Filter *.intunewin | Remove-Item -Force
    & $tool -c $source -s 'Install-SmartAgent.ps1' -o $output -q | Out-Null
    $package = Get-ChildItem -Path $output -Filter *.intunewin | Select-Object -First 1
    if (-not $package) { throw 'IntuneWinAppUtil created no .intunewin file.' }

    # Read Detection.xml and the encrypted content from the package
    Add-Type -AssemblyName System.IO.Compression.FileSystem
    $zip = [System.IO.Compression.ZipFile]::OpenRead($package.FullName)
    try {
        $entry = $zip.Entries | Where-Object { $_.FullName -eq 'IntuneWinPackage/Metadata/Detection.xml' }
        $reader = New-Object System.IO.StreamReader($entry.Open())
        [xml]$detection = $reader.ReadToEnd()
        $reader.Close()
        $info = $detection.ApplicationInfo
        $contentEntry = $zip.Entries | Where-Object { $_.FullName -eq ('IntuneWinPackage/Contents/' + $info.FileName) }
        $encryptedFile = Join-Path $output $info.FileName
        [System.IO.Compression.ZipFileExtensions]::ExtractToFile($contentEntry, $encryptedFile, $true)
    }
    finally { $zip.Dispose() }
    $encryptedSize = (Get-Item $encryptedFile).Length

    # 1. App object
    $appBody = @{
        '@odata.type'                   = '#microsoft.graph.win32LobApp'
        displayName                     = $AppName
        description                     = 'Line-of-business agent of Smart Inc.'
        publisher                       = 'Smart Inc.'
        fileName                        = $package.Name
        setupFilePath                   = 'Install-SmartAgent.ps1'
        installCommandLine              = 'powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\Install-SmartAgent.ps1'
        uninstallCommandLine            = 'cmd.exe /c rd /s /q "%ProgramData%\Smart\Agent"'
        applicableArchitectures         = 'x64'
        minimumSupportedWindowsRelease  = '1607'
        installExperience               = @{ runAsAccount = 'system'; deviceRestartBehavior = 'suppress'; maxRunTimeInMinutes = 15 }
        rules                           = @(
            @{
                '@odata.type'        = '#microsoft.graph.win32LobAppFileSystemRule'
                ruleType             = 'detection'
                path                 = '%ProgramData%\Smart\Agent'
                fileOrFolderName     = 'agent.log'
                check32BitOn64System = $false
                operationType        = 'exists'
                operator             = 'notConfigured'
                comparisonValue      = $null
            }
        )
        returnCodes                     = @(
            @{ returnCode = 0; type = 'success' },
            @{ returnCode = 1707; type = 'success' },
            @{ returnCode = 3010; type = 'softReboot' },
            @{ returnCode = 1641; type = 'hardReboot' },
            @{ returnCode = 1618; type = 'retry' }
        )
    }
    $app = Invoke-Graph -Method POST -Uri "$graph/deviceAppManagement/mobileApps" -Body $appBody
    $appId = $app.id
    Write-Host ("Created app '{0}'." -f $AppName) -ForegroundColor Green

    # 2. Content version and file
    $appUri = "$graph/deviceAppManagement/mobileApps/$appId/microsoft.graph.win32LobApp"
    $cv = Invoke-Graph -Method POST -Uri "$appUri/contentVersions" -Body @{}
    $fileBody = @{
        '@odata.type' = '#microsoft.graph.mobileAppContentFile'
        name          = $info.FileName
        size          = [int64]$info.UnencryptedContentSize
        sizeEncrypted = [int64]$encryptedSize
        manifest      = $null
        isDependency  = $false
    }
    $file = Invoke-Graph -Method POST -Uri ("$appUri/contentVersions/{0}/files" -f $cv.id) -Body $fileBody
    $fileUri = "$appUri/contentVersions/{0}/files/{1}" -f $cv.id, $file.id
    $file = Wait-FileState -Uri $fileUri -Success 'azureStorageUriRequestSuccess'

    # 3. Upload to Azure Storage in blocks of 4 MB
    $bytes = [System.IO.File]::ReadAllBytes($encryptedFile)
    $blockSize = 4MB
    $blockIds = @()
    for ($offset = 0; $offset -lt $bytes.Length; $offset += $blockSize) {
        $length = [Math]::Min($blockSize, $bytes.Length - $offset)
        $chunk = New-Object byte[] $length
        [Array]::Copy($bytes, $offset, $chunk, 0, $length)
        $blockId = [Convert]::ToBase64String([Text.Encoding]::ASCII.GetBytes($blockIds.Count.ToString('0000')))
        $blockIds += $blockId
        Invoke-RestMethod -Method Put -Uri ($file.azureStorageUri + '&comp=block&blockid=' + [uri]::EscapeDataString($blockId)) `
            -Headers @{ 'x-ms-blob-type' = 'BlockBlob' } -Body $chunk -ContentType 'application/octet-stream' | Out-Null
    }
    $blockList = '<?xml version="1.0" encoding="utf-8"?><BlockList>' + (($blockIds | ForEach-Object { '<Latest>' + $_ + '</Latest>' }) -join '') + '</BlockList>'
    Invoke-RestMethod -Method Put -Uri ($file.azureStorageUri + '&comp=blocklist') -Body $blockList -ContentType 'application/xml' | Out-Null

    # 4. Commit with the encryption info from Detection.xml
    $enc = $info.EncryptionInfo
    $commitBody = @{
        fileEncryptionInfo = @{
            encryptionKey        = $enc.EncryptionKey
            macKey               = $enc.MacKey
            initializationVector = $enc.InitializationVector
            mac                  = $enc.Mac
            profileIdentifier    = $enc.ProfileIdentifier
            fileDigest           = $enc.FileDigest
            fileDigestAlgorithm  = $enc.FileDigestAlgorithm
        }
    }
    Invoke-Graph -Method POST -Uri "$fileUri/commit" -Body $commitBody | Out-Null
    Wait-FileState -Uri $fileUri -Success 'commitFileSuccess' | Out-Null
    Invoke-Graph -Method PATCH -Uri "$graph/deviceAppManagement/mobileApps/$appId" -Body @{ '@odata.type' = '#microsoft.graph.win32LobApp'; committedContentVersion = $cv.id } | Out-Null
    Write-Host 'Uploaded and committed the package.' -ForegroundColor Green
}

# --- Assignment: required for the device group -------------------------------
$assignBody = @{
    mobileAppAssignments = @(
        @{
            '@odata.type' = '#microsoft.graph.mobileAppAssignment'
            intent        = 'required'
            target        = @{ '@odata.type' = '#microsoft.graph.groupAssignmentTarget'; groupId = $groupId }
            settings      = @{ '@odata.type' = '#microsoft.graph.win32LobAppAssignmentSettings'; notifications = 'showAll'; deliveryOptimizationPriority = 'notConfigured' }
        }
    )
}
Invoke-Graph -Method POST -Uri "$graph/deviceAppManagement/mobileApps/$appId/assign" -Body $assignBody | Out-Null
Write-Host ("Assigned as required to '{0}'." -f $GroupName) -ForegroundColor Green

# --- ESP: add to the blocking apps ---------------------------------------
$blocking = @($esp.selectedMobileAppIds | Where-Object { $_ })
if ($blocking -notcontains $appId) { $blocking += $appId }
$espBody = @{
    '@odata.type'                    = '#microsoft.graph.windows10EnrollmentCompletionPageConfiguration'
    selectedMobileAppIds             = $blocking
    allowDeviceUseOnInstallFailure   = $false
}
Invoke-Graph -Method PATCH -Uri ("$graph/deviceManagement/deviceEnrollmentConfigurations/{0}" -f $esp.id) -Body $espBody | Out-Null
Write-Host ("'{0}' now blocks '{1}' ({2} blocking apps)." -f $EspName, $AppName, $blocking.Count) -ForegroundColor Green
