# Detection script for the Win32 app "German (Austria) language and region" (Win-AutoP Lab 4.2).
# Detected = de-DE is installed and is the system preferred UI language. STDOUT + exit 0 means installed.
$Language = 'de-DE'
if ((Get-InstalledLanguage -Language $Language -ErrorAction SilentlyContinue) -and ((Get-SystemPreferredUILanguage) -eq $Language)) {
    "$Language installed and set as system preferred UI language"
    exit 0
}
exit 1
