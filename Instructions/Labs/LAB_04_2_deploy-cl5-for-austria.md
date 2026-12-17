---
title: 'Lab 4.2 – Deploy CL5 for Austria'
lab:
    title: 'Lab 4.2 – Deploy CL5 for Austria'
    module: 'Day 1 – Prepare, register, deploy'
---

# Lab 4.2 – Deploy CL5 for Austria

**Estimated time:** 50 minutes

> **Draft:** This lab is new and has not been run in this environment yet. If a step behaves differently, tell the trainer.

**Goal:** Deploy CL5 – an English (US) image, like most OEM images – for a user in Austria: German display language, Austrian region and format, German keyboard, all installed by a blocking Win32 app in the enrollment status page before the user signs in.

**Why:** OEM and reseller images usually come in one language. The **Language (Region)** setting of a deployment profile can only pick a language that is already in the image – it never installs one. Corporations therefore ship one image and add the local language during the ESP, per region group tag. This lab builds that chain for one country.

## Register CL5 with group tag Austria

1. Register CL5 from OOBE exactly as CL3 in [Lab 3.1](LAB_03_1_register-cl3-from-oobe.html) steps 1 to 5, but with group tag `Austria`. CL5 runs English (US), so the keyboard in OOBE is US – check the pasted lines for swapped characters again.

   ```powershell
   Set-ExecutionPolicy -Scope Process -ExecutionPolicy RemoteSigned -Force
   Install-Script -Name Get-WindowsAutopilotInfoCommunity -Force
   $env:Path += ";C:\Program Files\WindowsPowerShell\Scripts"
   Get-WindowsAutopilotInfoCommunity -Online -GroupTag Austria
   ```

   After **1 device imported**, **Turn off** CL5. Don't let it continue OOBE.

2. Entra admin center → Groups → **New group** – Security, `Autopilot-Austria`, Dynamic Device, rule:

   ```text
   (device.devicePhysicalIds -any (_ -eq "[OrderID]:Austria"))
   ```

3. Intune admin center → Devices → Device onboarding → Enrollment → Windows Autopilot → **Deployment profiles** → Create profile → **Windows PC**. Name `Autopilot Austria UD`.

   | Setting | Value |
   |---|---|
   | Convert all targeted devices to Autopilot | No |
   | Deployment mode | User-Driven |
   | Join to Microsoft Entra ID as | Microsoft Entra joined |
   | Microsoft Software License Terms | Hide |
   | Privacy settings | Hide |
   | Hide change account options | Hide |
   | User account type | Standard |
   | Allow pre-provisioned deployment | No |
   | Language (Region) | **Operating system default** |
   | Automatically configure keyboard | Yes |
   | Apply device name template | Yes |
   | Enter a name | {% raw %}`AT-%RAND:5%`{% endraw %} |

   **Assignments** → Included groups → **Add groups** → `Autopilot-Austria`. Then **Create**.

   > **Why not German (Austria) in the profile:** The image has no German language pack. The profile could only select a language that is already installed – OOBE runs in English (US), and the Win32 app below brings German.

## Package the language app

4. On **SCCM**, open an elevated PowerShell and download the Microsoft Win32 Content Prep Tool ([GitHub](https://github.com/microsoft/Microsoft-Win32-Content-Prep-Tool)) and the lab files:

   ```powershell
   New-Item -Path C:\Software\IntuneWinAppUtil -ItemType Directory -Force | Out-Null
   Invoke-WebRequest -Uri 'https://raw.githubusercontent.com/microsoft/Microsoft-Win32-Content-Prep-Tool/master/IntuneWinAppUtil.exe' -OutFile 'C:\Software\IntuneWinAppUtil\IntuneWinAppUtil.exe' -UseBasicParsing
   Invoke-WebRequest -Uri 'https://github.com/happelm/Win-AutoP/archive/refs/heads/main.zip' -OutFile "$env:TEMP\Win-AutoP.zip" -UseBasicParsing
   Expand-Archive -Path "$env:TEMP\Win-AutoP.zip" -DestinationPath 'C:\Win-AutoP' -Force
   New-Item -Path C:\Software\Language -ItemType Directory -Force | Out-Null
   Copy-Item 'C:\Win-AutoP\Win-AutoP-main\Labfiles\Language\Install-DeviceLanguage.ps1' C:\Software\Language
   ```

5. Read `Install-DeviceLanguage.ps1` before you package it. Find the four parameters (`Language`, `Culture`, `GeoId`, `InputMethod`) and the order of the steps:

   | Step | Cmdlet | What it changes |
   |---|---|---|
   | 1 | `Install-Language -CopyToSettings -ExcludeFeatures` | Downloads the German language pack from Windows Update – without the optional features speech, handwriting and OCR (`-AllFeatures` adds them) – and makes German the system preferred UI language |
   | 2 | `Set-SystemPreferredUILanguage` | Sets German as system preferred UI language (again, in case the language was already installed) |
   | 3 | `Set-WinUserLanguageList`, `Set-Culture`, `Set-WinHomeLocation`, `Set-WinSystemLocale` | Keyboard, regional format, home location Austria, system locale – for the account that runs the script (SYSTEM) |
   | 4 | `Copy-UserInternationalSettingsToSystem` | Copies those settings to the welcome screen and to every new user profile |

   The script ends with exit code `3010` – Intune treats it as *soft reboot* and restarts the device before the user signs in. The display language needs that restart.

6. Build the package:

   ```powershell
   C:\Software\IntuneWinAppUtil\IntuneWinAppUtil.exe -c C:\Software\Language -s Install-DeviceLanguage.ps1 -o C:\Software\Output -q
   ```

   The result is `C:\Software\Output\Install-DeviceLanguage.intunewin`.

## Create the app and the ESP

7. Intune admin center → **Apps** → **Windows** → **Create** → **Windows app (Win32)**. Upload `Install-DeviceLanguage.intunewin`:

   | Setting | Value |
   |---|---|
   | Name | `German (Austria) language and region` |
   | Publisher | `Smart Inc.` |
   | Install command | `%SystemRoot%\Sysnative\WindowsPowerShell\v1.0\powershell.exe -ExecutionPolicy Bypass -File .\Install-DeviceLanguage.ps1` |
   | Uninstall command | `cmd.exe /c exit 0` |
   | Install behavior | System |
   | Device restart behavior | App install may force a device restart |
   | Return codes | keep the defaults – `3010` = **Soft reboot** |
   | Operating system architecture | 64-bit |
   | Minimum operating system | Windows 11 22H2 |
   | Detection rules | Use a custom detection script → `Detect-DeviceLanguage.ps1` from `C:\Win-AutoP\Win-AutoP-main\Labfiles\Language` |
   | Run script as 32-bit process on 64-bit clients | No |
   | Enforce script signature check and run script silently | No |
   | Assignment | Required → `Autopilot-Austria` |

   **Signature check No:** The detection script runs without signature verification, still in the background as SYSTEM – the user sees nothing. The label *… and run script silently* only belongs to **Yes** (Learn: *Select No (default) to run the script without signature verification*).

   **Why Sysnative:** The Intune Management Extension runs Win32 app commands as a 32-bit process. `Sysnative` starts the 64-bit PowerShell, which has the `LanguagePackManagement` module.

8. Apps → Windows → **Company Portal** (from Lab 4.1) → Properties → Assignments → Edit → add **Required** → `Autopilot-Austria`.

9. Devices → Device onboarding → Enrollment → **Enrollment Status Page** → Create. Name `ESP-Austria`:

   | Setting | Value |
   |---|---|
   | Show app and profile configuration progress | Yes |
   | Show an error when installation takes longer than specified number of minutes | **90** |
   | Show custom message when time limit or error occurs | Yes – `Setup failed. Call the Smart Inc. helpdesk.` |
   | Turn on log collection and diagnostics page for end users | Yes |
   | Only show page to devices provisioned by out-of-box experience (OOBE) | Yes |
   | Install Windows quality updates (might restart the device) | No |
   | Block device use until all apps and profiles are installed | Yes |
   | Allow users to reset device if installation error occurs | Yes |
   | Allow users to use device if installation error occurs | No |
   | Block device use until required apps are installed if they are assigned to the user/device | Selected → **German (Austria) language and region**, **Company Portal** |

   90 minutes instead of 60, because the language pack is downloaded during the ESP.

   **Assignments** → Included groups → **Add groups** → `Autopilot-Austria`. Then **Create**.

10. Windows Autopilot → **Devices**: wait until CL5 shows group tag `Austria` and profile status **Assigned** (`Autopilot Austria UD`).

## Deploy CL5

11. Hyper-V Manager: start CL5 and connect. OOBE runs in English (US) and shows your branding on the work account page.

    > **Keyboard in OOBE:** The profile hides the keyboard page and OOBE uses the US layout of the image. On a German keyboard type **@** with **Shift+2**, **Y** and **Z** are swapped, and **-** is on the **ß** key. German only arrives with the language app after the restart.

12. Sign in as User2 (`user2@<your tenant domain>`). In the **Device setup** phase of the ESP, expand **Apps**: `German (Austria) language and region` downloads and installs. This is the longest step – Windows Update delivers the language pack. Use the time to read the note on Learn's limits below.

    With all optional features the install took about 35 minutes in our lab test (3 GB RAM). To watch the progress, press **Shift+F10**, start `powershell` and run:

    ```powershell
    Get-WindowsCapability -Online | Where-Object Name -like '*de-DE*' | Format-Table Name, State
    Get-DeliveryOptimizationStatus | Format-Table FileId, FileSize, BytesFromHttp, Status
    ```

    The first command shows each language component switching from `NotPresent` to `Installed`, the second the download.

13. The device restarts after the app (exit code 3010). The account setup phase and the first sign-in of User2 already run in German.
14. On CL5, right-click Start → **Terminal**:

    ```powershell
    hostname
    Get-SystemPreferredUILanguage
    Get-InstalledLanguage
    Get-Culture | Select-Object Name, DisplayName
    Get-WinHomeLocation
    Get-WinUserLanguageList | Select-Object LanguageTag, InputMethodTips
    Get-Content "$env:ProgramData\Smart\Install-DeviceLanguage.log" -Tail 20
    ```

15. Intune admin center → Apps → Windows → `German (Austria) language and region` → **Device install status**: CL5 shows **Installed**. Devices → Windows → `AT-xxxxx`: primary user User2.

## Optional – Let users pick another language

16. A user in Austria who wants French gets it from the Company Portal, not from IT. The same package installs a language only, without touching the device defaults. Intune admin center → Apps → Windows → **Create** → **Windows app (Win32)** → upload `Install-DeviceLanguage.intunewin` again:

    | Setting | Value |
    |---|---|
    | Name | `French language pack` |
    | Publisher | `Smart Inc.` |
    | Install command | `%SystemRoot%\Sysnative\WindowsPowerShell\v1.0\powershell.exe -ExecutionPolicy Bypass -File .\Install-DeviceLanguage.ps1 -Language fr-FR -InstallOnly` |
    | Uninstall command | `cmd.exe /c exit 0` |
    | Install behavior | System |
    | Device restart behavior | No specific action |
    | Detection rules | Custom detection script → `Detect-LanguagePack-fr-FR.ps1` from `C:\Win-AutoP\Win-AutoP-main\Labfiles\Language`, 32-bit = No |
    | Assignment | **Available for enrolled devices** → **All users** |

    With `-InstallOnly` the script runs `Install-Language` without `-CopyToSettings` and exits with 0: German stays the device default.

17. On CL5, as User2: open **Company Portal** (**Unternehmensportal**) → **Apps** → `French language pack` → **Install**. Wait until it shows **Installed** – the download takes several minutes.
18. Settings → **Time & language** → **Language & region**: French is listed. Select it under **Windows display language**, sign out and sign in again. Switch back to German the same way.

    > **Why available and not required:** Required would install French on every device of the group and cost ESP time. An available app is installed only by the users who ask for it – after the desktop, without blocking the deployment.

### Checkpoint

- [ ] CL5 is registered with group tag `Austria` and member of `Autopilot-Austria`
- [ ] The ESP blocked on `German (Austria) language and region` and restarted the device
- [ ] `hostname` returns `AT-` plus five random characters
- [ ] `Get-SystemPreferredUILanguage` returns `de-DE`, `Get-Culture` returns `de-AT`
- [ ] The first sign-in of User2 shows a German desktop with the German keyboard
- [ ] You can explain why the profile setting **Language (Region)** doesn't install German
- [ ] Optional: User2 installed French from the Company Portal and switched the display language

**Note:** The Learn page of the **LanguagePackManagement CSP** lists it for Windows Insider Preview only, and installing goes through an *Execute* node – there is no settings catalog setting you could add to an Autopilot profile. The PowerShell module `LanguagePackManagement` (Windows 11 and Windows Server 2022 or later) is the supported way for an app.

**Note:** Windows 11 removes preinstalled languages that no user has used, through the scheduled task `LPRemove`. A language installed by `Install-Language -CopyToSettings` is the system preferred UI language and isn't touched. If you preinstall several languages in an image, the policy `BlockCleanupOfUnusedPreinstalledLangPacks` keeps them.

**Note:** Another country is another group tag, profile, app parameter set and ESP – for example `-Language fr-FR -Culture fr-CH -GeoId 223 -InputMethod '100C:0000100C'` for Switzerland (French). Keep the profiles identical otherwise. Large OEM customers get multi-language images with an `Oobe.xml` per region instead; then the profile can pick the language.

**Note:** `Install-Language` needs Windows Update access. Behind a proxy or with Windows Update blocked during the ESP, the app times out – the 90-minute ESP limit and the log in `%ProgramData%\Smart` show you where.

<!-- Sources: Learn – Install-Language (LanguagePackManagement, -CopyToSettings), Set-SystemPreferredUILanguage, Copy-UserInternationalSettingsToSystem (Windows 11, WelcomeScreen/NewUser, restart), LanguagePackManagement CSP (Insider only, StartInstallation execute), Language packs for Windows (LPRemove, BlockCleanupOfUnusedPreinstalledLangPacks), Windows Autopilot profile settings (Language (Region)), Prepare Win32 app content for upload (IntuneWinAppUtil -c -s -o -q), Win32 app management (return code 3010 soft reboot, 32-bit IME -> Sysnative), Table of Geographical Locations (GeoId 14 Austria). Lab test 2026-12-17 (Michael): worked, German everywhere incl. sign-in screen, no language switcher in the taskbar; ~35 min with all features at 3 GB RAM. VERIFY: runtime with -ExcludeFeatures; optional part – whether fr-FR installed by SYSTEM without -CopyToSettings appears for User2 under Windows display language right away; Company Portal app name in German UI; runtime of Install-Language in the ESP (download size, minutes); ESP soft reboot on 3010 during device setup; Set-WinUserLanguageList/Set-Culture as SYSTEM + Copy-UserInternationalSettingsToSystem yields de-AT for the first user; keyboard layout 0C07:00000407 shown as German (Austria) / German; Win32 app wizard labels (Create vs Add). -->
