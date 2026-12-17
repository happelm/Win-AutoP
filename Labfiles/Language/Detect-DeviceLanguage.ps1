# Detection script for the Win32 app "German (Austria) language and region" (Win-AutoP Lab 4.2).
# Detected = de-DE is installed and the system preferred UI language is German (de-AT after the app,
# because the regional settings are copied to the system). STDOUT + exit 0 means installed.
$Language = 'de-DE'
$ui = Get-SystemPreferredUILanguage
if ((Get-InstalledLanguage -Language $Language -ErrorAction SilentlyContinue) -and ($ui -like "$($Language.Split('-')[0])-*")) {
    "$Language installed, system preferred UI language $ui"
    exit 0
}
exit 1
