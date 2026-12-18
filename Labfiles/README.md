# Lab files

| File | Lab | Purpose |
|---|---|---|
| `Set-HyperVBiosIdentity.ps1` | 0.1 | New BIOS serial number and GUID for the cloned CL1 and CL2 (run on the Hyper-V host, VM off) |
| `Language/Install-DeviceLanguage.ps1` | 4.2 | Win32 app: installs de-DE with Install-Language, sets region, format and keyboard to German (Austria) for the device and new users, exit 3010; `-InstallOnly` only installs a language (self-service) |
| `Language/Detect-DeviceLanguage.ps1` | 4.2 | Detection script for that app |
| `Language/Detect-LanguagePack-fr-FR.ps1` | 4.2 (optional) | Detection script for the self-service app *French language pack* (same package, `-Language fr-FR -InstallOnly`) |
| `DevicePreparation/DP-OobeSettings.ps1` | 5.1 | Platform script in the device preparation policy: marker file plus `AutoAcceptSsoPermission` (no EEA single sign-on prompt in the Company Portal) |
| `Recovery/New-PointInTimeRestoreProfile.ps1` | 6.0 | Creates the custom profile *CL3 Point-in-time restore* (four Recovery CSP OMA-URI settings) with Microsoft Graph and assigns it to `Autopilot-Finance` |
| `HybridJoin/ConfigureSCP.ps1` | 7.2 | Creates the service connection point for Microsoft Entra hybrid join in the forest (run on DC1 as Enterprise Admin) |
| `Troubleshooting/New-SmartAgentApp.ps1` | 10.1 | Builds the Win32 app *Smart Agent* with IntuneWinAppUtil, uploads it with Microsoft Graph, assigns it as required to `Autopilot-Finance` and adds it to the blocking apps of `ESP-Finance` (run on the lab host) |
