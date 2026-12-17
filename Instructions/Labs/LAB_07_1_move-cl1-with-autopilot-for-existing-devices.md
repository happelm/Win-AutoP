---
title: 'Lab 7.1 – Move CL1 with Autopilot for existing devices'
lab:
    title: 'Lab 7.1 – Move CL1 with Autopilot for existing devices'
    module: 'Day 2 – Migrate, customize, operate'
---

# Lab 7.1 – Move CL1 with Autopilot for existing devices

**Estimated time:** 105 minutes

> **Draft:** This lab is new and has not been run in this environment yet. If a step behaves differently, tell the trainer.

**Goal:** Reinstall CL1 with a ConfigMgr task sequence that drops an Autopilot profile JSON, so it comes back as Entra joined, Intune-managed device for User1.

**Why:** This is the wipe-and-load path from a domain-joined ConfigMgr client to a cloud-native device – one task sequence, no USB stick, no hash needed beforehand.

## Export the profile as JSON

1. Intune admin center → Windows Autopilot → **Deployment profiles** → Create profile → Windows PC. Name `Autopilot-Existing UD`, same settings as `Autopilot-Finance UD` (Lab 4.1), but name template {% raw %}`EXS-%RAND:5%`{% endraw %}. **Don't assign it** – CL1 gets it through the JSON file.
2. On SCCM, in an elevated PowerShell, install the modules (NuGet and the gallery may ask for confirmation):

   ```powershell
   Install-PackageProvider -Name NuGet -MinimumVersion 2.8.5.201 -Force
   Install-Module -Name WindowsAutopilotIntune -MinimumVersion 5.4.0 -Force
   Install-Module -Name Microsoft.Graph.Groups, Microsoft.Graph.Authentication, Microsoft.Graph.Identity.DirectoryManagement -Force
   ```

3. Sign in and export only the new profile into the source share of the package. Sign in with your tenant admin and consent if asked:

   ```powershell
   Connect-MgGraph -Scopes 'DeviceManagementServiceConfig.ReadWrite.All', 'Device.ReadWrite.All', 'DeviceManagementManagedDevices.ReadWrite.All', 'Domain.ReadWrite.All', 'Group.ReadWrite.All', 'GroupMember.ReadWrite.All', 'User.Read' -NoWelcome
   New-Item -ItemType Directory -Path 'C:\Sources\Autopilot\Existing' -Force | Out-Null
   Get-AutopilotProfile | Where-Object displayName -eq 'Autopilot-Existing UD' |
       ConvertTo-AutopilotConfigurationJSON |
       Set-Content -Encoding Ascii -Path 'C:\Sources\Autopilot\Existing\AutopilotConfigurationFile.json'
   ```

4. Open the file in Notepad. Find `CloudAssignedTenantDomain`, `CloudAssignedDeviceName` and `CloudAssignedOobeConfig`. The file name must stay exactly `AutopilotConfigurationFile.json`.

   VERIFY: source share of the pod (`C:\Sources` shared as `\\SCCM\Sources`).

## Import the Windows 11 image

5. The pod's ConfigMgr has no Windows 11 image yet. The lab host has a prepared, sysprepped Windows 11 VHDX in `C:\Files`. Turn it into a WIM on the lab host and copy the WIM into the SCCM VM. In an elevated PowerShell on the **lab host** (replace `<name>` with the file name and `SCCM` with the VM name from `Get-VM` if it differs):

   ```powershell
   $vhd = Mount-DiskImage -ImagePath 'C:\Files\<name>.vhdx' -Access ReadOnly -PassThru
   $win = Get-Disk -Number ($vhd | Get-DiskImage).Number | Get-Partition | Get-Volume |
       Where-Object { $_.DriveLetter -and (Test-Path "$($_.DriveLetter):\Windows\System32") }
   New-WindowsImage -CapturePath "$($win.DriveLetter):\" -ImagePath 'C:\Files\Win11.wim' -Name 'Windows 11 Enterprise' -CompressionType Max
   Dismount-DiskImage -ImagePath 'C:\Files\<name>.vhdx'
   Enable-VMIntegrationService -VMName SCCM -Name 'Guest Service Interface'
   Copy-VMFile -Name SCCM -SourcePath 'C:\Files\Win11.wim' -DestinationPath 'C:\Sources\OS\Win11\Win11.wim' -FileSource Host -CreateFullPath
   ```

   Capture and copy take 15–30 minutes – go on with step 7 and the package on SCCM meanwhile. `Copy-VMFile` copies through the Hyper-V guest services, no network between host and pod needed.

6. ConfigMgr console → Software Library → Operating Systems → **Operating System Images** → Add Operating System Image → path `\\SCCM\Sources\OS\Win11\Win11.wim`. Name `Windows 11 Enterprise`. Finish, then **Distribute Content** to the distribution point.
7. Operating Systems → **Boot Images**: check that the x64 boot image is distributed (**Content Status** green). Distribute it if not.

   > **While the content distributes:** Go on with the package. The task sequence wizard only needs the objects, not finished distribution – the deployment in step 19 does.

## Build the package and the task sequence

8. ConfigMgr console → Software Library → Application Management → **Packages** → Create Package. Name `Autopilot profile – Existing`, **This package contains source files**, source folder `\\SCCM\Sources\Autopilot\Existing`. Next → **Do not create a program**. Finish, then **Distribute Content** to the distribution point.
9. Software Library → Operating Systems → **Task Sequences** → Create Task Sequence → **Deploy Windows Autopilot for existing devices**:

   | Page | Setting | Value |
   |---|---|---|
   | Task sequence information | Name | `Autopilot for existing devices – Existing` |
   | Task sequence information | Boot image | the x64 boot image of the site |
   | Install Windows | Image package | `Windows 11 Enterprise` (step 6) |
   | Install Windows | Image index | 1 |
   | Install Windows | Partition and format the target computer | selected |
   | Install Windows | Configure task sequence for use with BitLocker | **not** selected |
   | Install Windows | Product key | empty |
   | Install Windows | Local administrator | Randomly generate … and disable (default) |
   | Install ConfigMgr client | Properties | leave empty |
   | Install software updates | | Do not install any software updates |
   | Install applications | | none |
   | Prepare System for Windows Autopilot | Package | `Autopilot profile – Existing` |
   | Prepare System for Windows Autopilot | Shutdown computer after this task sequence completes | not selected |

10. Edit the task sequence. Select **Prepare Windows for Capture** → Add → General → **Run Command Line**. Name `Sysprep`, command line:

   ```text
   C:\Windows\System32\Sysprep\Sysprep.exe /oobe /reboot
   ```

   Then select **Prepare Windows for Capture** again → **Remove** → Yes. OK.

> **Why replace the capture step:** *Prepare Windows for Capture* runs Sysprep with `/generalize`, and `/generalize` deletes `AutopilotConfigurationFile.json`. Without the file, OOBE never starts Autopilot (Learn: Windows Autopilot known issues).

## Add English to the German image

The Windows 11 image of the pod is German. The deployment profile can only choose a language that is already in the image – it can't install one. So English comes as a Win32 app that blocks the device phase of the ESP: the language is installed and set as device default **before** User1's profile is created.

11. On SCCM, download the [lab files](https://github.com/happelm/Win-AutoP/tree/main/Labfiles) and copy `Labfiles\Language` to `C:\Sources\Language`. Download the Microsoft Win32 Content Prep Tool (`IntuneWinAppUtil.exe`) from its GitHub repository `microsoft/Microsoft-Win32-Content-Prep-Tool` and package the script:

    ```powershell
    .\IntuneWinAppUtil.exe -c C:\Sources\Language -s Install-DeviceLanguage.ps1 -o C:\Sources\Language-out -q
    ```

12. Entra admin center → Groups → New group: security, **Dynamic Device**, name `Autopilot-Existing`, rule:

    ```text
    (device.devicePhysicalIds -any (_ -eq "[OrderID]:Existing"))
    ```

    CL1 is registered with group tag `Existing` since Lab 3.2. Assign **no deployment profile** to this group – CL1 gets its profile from the JSON.

13. Intune admin center → Apps → Windows → Create → **Windows app (Win32)** → select `Install-DeviceLanguage.intunewin`. Name `English (United States) language`:

    | Setting | Value |
    |---|---|
    | Install command | `%SystemRoot%\Sysnative\WindowsPowerShell\v1.0\powershell.exe -ExecutionPolicy Bypass -File .\Install-DeviceLanguage.ps1 -Language en-US` |
    | Uninstall command | `cmd.exe /c exit 0` |
    | Install behavior | System |
    | Device restart behavior | Determine behavior based on return codes |
    | Return code 3010 | Soft reboot |
    | Operating system architecture / minimum OS | 64-bit, Windows 11 22H2 |
    | Detection rules | Use a custom detection script → `Detect-DeviceLanguage.ps1`, run as 32-bit process: **No** |
    | Assignment | Required → `Autopilot-Existing` |

14. Devices → Device onboarding → Enrollment → **Enrollment Status Page** → Create `ESP-Existing`, same settings as `ESP-Finance` (Lab 4.1), but **Block device use until required apps are installed** → Selected → `English (United States) language`. Assign to `Autopilot-Existing`.

> **Why a Win32 app and not the LanguagePackManagement CSP:** The CSP does exactly this (`Install/en-US`, `CopyToDeviceInternationalSettings`, `StartInstallation`), but Learn lists it for Windows Insider Preview builds only, and the install is an EXECUTE command. The PowerShell cmdlets `Install-Language` and `Set-SystemPreferredUILanguage` call the same provider and run on released Windows 11. When the CSP reaches the settings catalog, swap the app for a profile.

## Let CL1 in

15. CL1 still runs Windows: read its corporate identifier in PowerShell on CL1:

   ```powershell
   Get-CimInstance -ClassName Win32_ComputerSystem | ForEach-Object { $_.Manufacturer, $_.Model, (Get-CimInstance -ClassName Win32_BIOS).SerialNumber -join ',' }
   ```

16. Save the output as one line, no header, in `C:\Win-AutoP\CL1-corporate.csv` on the lab host and upload it: Intune admin center → Devices → Device onboarding → Enrollment → **Corporate device identifiers** → Add → Upload CSV file → **Manufacturer, model, and serial number (Windows only)**.

   Without it, the block on personal devices from Lab 2.1 can stop the enrollment: Learn lists Autopilot for existing devices as *corporate, but blocked by the personal enrollment restriction* unless a corporate identifier matches.

17. Windows Autopilot → Devices → CL1: profile status must still be **Not assigned**. If a profile were assigned, OOBE would use it instead of the JSON.

## Run it

18. ConfigMgr console → Assets and Compliance → **Device Collections** → Create Device Collection `Autopilot existing – CL1`, limiting collection **All Systems**, direct rule **CL1**.
19. Deploy the task sequence to the collection: Purpose **Available**, make available to **Only Configuration Manager clients**, user experience **Show Task Sequence progress**. Distribute the content of all referenced packages if the wizard asks.
20. On CL1, sign in as User1. In **Software Center** → Operating Systems (refresh with Configuration Manager → Actions → **Machine Policy Retrieval & Evaluation Cycle** if nothing is listed) → `Autopilot for existing devices – Existing` → **Install** → confirm.

    > **While you wait (30–45 minutes):** Follow the task sequence steps. The device restarts into WinPE, wipes the disk, applies Windows, copies the JSON to `C:\Windows\Provisioning\Autopilot\` and runs Sysprep. Which of CL1's AD and ConfigMgr records will be stale after this lab?

21. CL1 restarts into OOBE. The pages of the profile are skipped, the work account page shows your branding. Sign in as **User1** and follow the enrollment status page to the desktop.

## Check the result

22. On CL1:

    ```powershell
    hostname
    dsregcmd /status | Select-String 'AzureAdJoined', 'DomainJoined', 'TenantName'
    Get-Content "$env:windir\Provisioning\Autopilot\AutopilotConfigurationFile.json"
    Get-InstalledLanguage
    Get-SystemPreferredUILanguage
    Get-Content "$env:ProgramData\Smart\Install-DeviceLanguage.log"
    ```

    VERIFY: whether the JSON file is still there after OOBE.

23. Intune admin center → Devices → Windows: `EXS-xxxxx` with primary user User1. Windows Autopilot → Devices → CL1: **Associated Intune device** is filled.

### Checkpoint

- [ ] `hostname` returns `EXS-` plus five random characters
- [ ] `dsregcmd /status`: `AzureAdJoined : YES`, `DomainJoined : NO`
- [ ] CL1 is enrolled in Intune as corporate device with primary user User1
- [ ] User1's desktop is in English (`Get-SystemPreferredUILanguage` returns `en-US`), region and keyboard stay German (Austria)
- [ ] CL1 stays a registered Autopilot device (from Lab 3.2) – after the next reset it runs Autopilot again
- [ ] You can name the stale records CL1 left behind

**Note:** The JSON file only makes the deployment available once. It doesn't register the device. A device that is reset later runs Autopilot again only if it is registered – CL1 is, since Lab 3.2. In production, register the device before or right after the migration (Learn: Windows Autopilot deployment for existing devices – Register device).

**Note:** CL1 left the domain, but its computer object in `OU=Cloud` and its ConfigMgr record stay. Clean them up in Lab 10.2.

**Note:** Microsoft recommends no software updates and no applications in this task sequence – they make it much longer. Install apps and updates from Intune after OOBE, the same way as on a new device.

<!-- Sources: Learn – Windows Autopilot deployment for existing devices tutorial steps 2-10 (modules, Connect-MgGraph scopes, Get-AutopilotProfile | ConvertTo-AutopilotConfigurationJSON, Set-Content -Encoding Ascii, package without program, TS wizard settings, replace Prepare Windows for Capture with Sysprep /oobe /reboot, assigned profile wins over JSON, JSON doesn't register); Identify devices as corporate-owned (existing devices row, CSV, PowerShell one-liner); Known issues (/generalize deletes the JSON). No Windows 11 image in the pod's ConfigMgr; source = prepared Windows 11 VHDX in C:\Files (Michael 2026-12-08). VHDX on the lab host, sysprepped (Michael 2026-12-08); copy into SCCM via Copy-VMFile (Hyper-V guest services). VERIFY: VHDX file name; pod source share; JSON path after OOBE; whether %RAND% name template is honored from the JSON. Language: Learn – LanguagePackManagement CSP (Insider only, EXECUTE StartInstallation, CopyToDeviceInternationalSettings, sets cleanup block), Install-Language / Set-SystemPreferredUILanguage (restart or new sign-in needed, new accounts get the language), Configure Windows Autopilot profiles (Language (Region) needs Ethernet). VERIFY: Get-InstalledLanguage property LanguageId; Install-Language from Windows Update inside ESP (time, proxy); ESP soft reboot on 3010 in device phase; Sysnative path. -->
