<#
.SYNOPSIS
    Installs a Windows display language and makes it the device default (Win-AutoP Lab 7.1).
.DESCRIPTION
    Runs as Win32 app in system context during the device phase of the enrollment status page.
    Install-Language (LanguagePackManagement module, Windows 11) downloads the language pack and features
    from Windows Update. -CopyToSettings sets the system preferred UI language, the system locale and the
    defaults for new users, so the first user who signs in after the ESP gets the new language.
    Exits with 3010 so that Intune restarts the device before the user signs in.
.EXAMPLE
    %SystemRoot%\Sysnative\WindowsPowerShell\v1.0\powershell.exe -ExecutionPolicy Bypass -File .\Install-DeviceLanguage.ps1 -Language en-US
#>
param(
    [string]$Language = 'en-US'
)

$logFolder = Join-Path $env:ProgramData 'Smart'
New-Item -Path $logFolder -ItemType Directory -Force | Out-Null
Start-Transcript -Path (Join-Path $logFolder 'Install-DeviceLanguage.log') -Append | Out-Null

try {
    if ((Get-InstalledLanguage).LanguageId -contains $Language) {
        "Language $Language is already installed."
    } else {
        "Installing $Language ..."
        Install-Language -Language $Language -CopyToSettings -ErrorAction Stop | Out-String
    }
    Set-SystemPreferredUILanguage -Language $Language -ErrorAction Stop
    "System preferred UI language: $(Get-SystemPreferredUILanguage)"
    Stop-Transcript | Out-Null
    exit 3010
}
catch {
    "Failed: $($_.Exception.Message)"
    Stop-Transcript | Out-Null
    exit 1
}
