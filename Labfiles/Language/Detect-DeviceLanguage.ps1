# Detection script for the Win32 app "English (United States) language" (Win-AutoP Lab 7.1).
# Detected = en-US is installed and is the system preferred UI language. Output on STDOUT + exit 0 means installed.
$Language = 'en-US'
if (((Get-InstalledLanguage).LanguageId -contains $Language) -and ((Get-SystemPreferredUILanguage) -eq $Language)) {
    "$Language installed and set as system preferred UI language"
    exit 0
}
exit 1
