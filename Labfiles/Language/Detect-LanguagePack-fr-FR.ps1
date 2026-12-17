# Detection script for the available Win32 app "French language pack" (Win-AutoP Lab 4.2, optional part).
# Detected = fr-FR is installed on the device. STDOUT + exit 0 means installed.
$Language = 'fr-FR'
if (Get-InstalledLanguage -Language $Language -ErrorAction SilentlyContinue) {
    "$Language installed"
    exit 0
}
exit 1
