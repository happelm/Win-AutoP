<#
.SYNOPSIS
    Installs a Windows display language and sets language, region and keyboard as device default (Win-AutoP Lab 4.2).
.DESCRIPTION
    Runs as Win32 app in system context during the device phase of the enrollment status page, before the
    first user profile exists. Default: German display language on an English (US) image, Austrian region.
      1. Install-Language (LanguagePackManagement module, Windows 11) downloads the language pack from
         Windows Update - by default without the optional features (speech, handwriting, OCR), use
         -AllFeatures to include them; -CopyToSettings makes it the system preferred UI language and the
         default for new users.
      2. Region and format (culture), home location, system locale and keyboard are set for the running
         account (SYSTEM) and copied to the welcome screen and to new users.
    Exits with 3010 so that Intune restarts the device before the user signs in.
.EXAMPLE
    %SystemRoot%\Sysnative\WindowsPowerShell\v1.0\powershell.exe -ExecutionPolicy Bypass -File .\Install-DeviceLanguage.ps1
.EXAMPLE
    ... -File .\Install-DeviceLanguage.ps1 -Language fr-FR -Culture fr-CH -GeoId 223 -InputMethod '100C:0000100C'
.EXAMPLE
    ... -File .\Install-DeviceLanguage.ps1 -Language fr-FR -InstallOnly
    Self-service variant (available app in the Company Portal): only installs the language, changes no device
    default and needs no restart. The user picks it in Settings -> Time & language and signs out and in.
#>
param(
    [string]$Language    = 'de-DE',          # display language (language pack)
    [string]$Culture     = 'de-AT',          # regional format and system locale
    [int]   $GeoId       = 14,               # home location: 14 = Austria (Table of Geographical Locations)
    [string]$InputMethod = '0C07:00000407',  # German (Austria) locale with German keyboard layout
    [switch]$InstallOnly,                    # only install the language, keep all device defaults
    [switch]$AllFeatures                     # also install optional features (speech, handwriting, OCR) - takes longer
)

$logFolder = Join-Path $env:ProgramData 'Smart'
New-Item -Path $logFolder -ItemType Directory -Force | Out-Null
Start-Transcript -Path (Join-Path $logFolder 'Install-DeviceLanguage.log') -Append | Out-Null

try {
    if ($InstallOnly) {
        if (Get-InstalledLanguage -Language $Language -ErrorAction SilentlyContinue) {
            "Language $Language is already installed."
        } else {
            "Installing $Language from Windows Update (install only) ..."
            Install-Language -Language $Language -ExcludeFeatures:(-not $AllFeatures) -ErrorAction Stop | Out-String
        }
        Stop-Transcript | Out-Null
        exit 0
    }
    if (Get-InstalledLanguage -Language $Language -ErrorAction SilentlyContinue) {
        "Language $Language is already installed."
    } else {
        "Installing $Language from Windows Update ..."
        Install-Language -Language $Language -CopyToSettings -ExcludeFeatures:(-not $AllFeatures) -ErrorAction Stop | Out-String
    }
    Set-SystemPreferredUILanguage -Language $Language -ErrorAction Stop

    # Region, format, keyboard for the current account (SYSTEM) ...
    $list = New-WinUserLanguageList -Language $Culture
    $list[0].InputMethodTips.Clear()
    $list[0].InputMethodTips.Add($InputMethod)
    Set-WinUserLanguageList -LanguageList $list -Force
    Set-Culture -CultureInfo $Culture
    Set-WinHomeLocation -GeoId $GeoId
    Set-WinSystemLocale -SystemLocale $Culture
    # ... copied to the welcome screen and to every new user profile
    Copy-UserInternationalSettingsToSystem -WelcomeScreen $true -NewUser $true

    "Preferred UI language: $(Get-SystemPreferredUILanguage)  Culture: $Culture  GeoId: $GeoId  Input: $InputMethod"
    Stop-Transcript | Out-Null
    exit 3010
}
catch {
    "Failed: $($_.Exception.Message)"
    Stop-Transcript | Out-Null
    exit 1
}
