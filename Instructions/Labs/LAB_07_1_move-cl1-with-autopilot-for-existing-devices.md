---
title: 'Lab 7.1 – Move CL1 with Autopilot for existing devices'
lab:
    title: 'Lab 7.1 – Move CL1 with Autopilot for existing devices'
    module: 'Day 2 – Migrate, customize, operate'
---

# Lab 7.1 – Move CL1 with Autopilot for existing devices

**Estimated time:** 90 minutes

> **Draft:** This lab is new and has not been run in this environment yet. If a step behaves differently, tell the trainer.

**Goal:** Reinstall CL1 with a ConfigMgr task sequence that drops an Autopilot profile JSON, so it comes back as Entra joined, Intune-managed device for User1.

**Why:** This is the wipe-and-load path from a domain-joined ConfigMgr client to a cloud-native device – one task sequence, no USB stick, no hash needed beforehand.

## Start the image capture

1. The pod's ConfigMgr has no Windows 11 image yet. The lab host has a prepared, sysprepped Windows 11 VHDX: `C:\Files\AP-Templates\Win1126H2-syspreped-de.vhdx`. Turn it into a WIM on the lab host and copy the WIM into the SCCM VM. In an elevated PowerShell on the **lab host**:

   ```powershell
   $vhd = Mount-DiskImage -ImagePath 'C:\Files\AP-Templates\Win1126H2-syspreped-de.vhdx' -Access ReadOnly -PassThru
   $win = Get-Disk -Number ($vhd | Get-DiskImage).Number | Get-Partition | Get-Volume |
       Where-Object { $_.DriveLetter -and (Test-Path "$($_.DriveLetter):\Windows\System32") }
   New-WindowsImage -CapturePath "$($win.DriveLetter):\" -ImagePath 'C:\Files\Win11.wim' -Name 'Windows 11 Enterprise' -CompressionType Max
   Dismount-DiskImage -ImagePath 'C:\Files\AP-Templates\Win1126H2-syspreped-de.vhdx'
   Enable-VMIntegrationService -VMName SCCM -Name 'Guest Service Interface'
   Copy-VMFile -Name SCCM -SourcePath 'C:\Files\Win11.wim' -DestinationPath 'C:\Software\OS\Win11\Win11.wim' -FileSource Host -CreateFullPath
   ```

   Capture and copy take 15–30 minutes – go on with the profile export, the package and the boot image on SCCM meanwhile. `Copy-VMFile` copies through the Hyper-V guest services, no network between host and pod needed.

## Export the profile as JSON

2. Intune admin center → Devices → Device onboarding → Enrollment → Windows Autopilot → **Deployment profiles** → Create profile → **Windows PC**. Name `Autopilot Existing UD`:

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
   | Language (Region) | Operating system default |
   | Automatically configure keyboard | Yes |
   | Apply device name template | Yes |
   | Enter a name | {% raw %}`EXS-%RAND:5%`{% endraw %} |

   **Don't assign it** – CL1 gets it through the JSON file.

3. On SCCM, in an elevated PowerShell, install the modules (NuGet and the gallery may ask for confirmation):

   ```powershell
   Install-PackageProvider -Name NuGet -MinimumVersion 2.8.5.201 -Force
   Install-Module -Name WindowsAutopilotIntune -MinimumVersion 5.4.0 -Force
   Install-Module -Name Microsoft.Graph.Groups, Microsoft.Graph.Authentication, Microsoft.Graph.Identity.DirectoryManagement -Force
   ```

4. Sign in and export only the new profile into the source share of the package. Sign in with your tenant admin and consent if asked:

   ```powershell
   Connect-MgGraph -Scopes 'DeviceManagementServiceConfig.ReadWrite.All', 'Device.ReadWrite.All', 'DeviceManagementManagedDevices.ReadWrite.All', 'Domain.ReadWrite.All', 'Group.ReadWrite.All', 'GroupMember.ReadWrite.All', 'User.Read' -NoWelcome
   New-Item -ItemType Directory -Path 'C:\Software\Autopilot\Existing' -Force | Out-Null
   Get-AutopilotProfile | Where-Object displayName -eq 'Autopilot Existing UD' |
       ConvertTo-AutopilotConfigurationJSON |
       Set-Content -Encoding Ascii -Path 'C:\Software\Autopilot\Existing\AutopilotConfigurationFile.json'
   ```

5. Open the file in Notepad. Find `CloudAssignedTenantDomain`, `CloudAssignedDeviceName` and `CloudAssignedOobeConfig`. The file name must stay exactly `AutopilotConfigurationFile.json`.

## Build the package and distribute the boot image

6. ConfigMgr console → Software Library → Application Management → **Packages** → Create Package. Name `Autopilot profile – Existing`, **This package contains source files**, source folder `\\SCCM\Software$\Autopilot\Existing`. Next → **Do not create a program**. Finish, then **Distribute Content** to the distribution point.
7. Software Library → Operating Systems → **Boot Images** → the x64 boot image → **Distribute Content** to the distribution point. The pod's boot image isn't distributed yet.

## Import the image and build the task sequence

8. When `Copy-VMFile` has finished: Operating Systems → **Operating System Images** → Add Operating System Image → path `\\SCCM\Software$\OS\Win11\Win11.wim`. Name `Windows 11 Enterprise`. Finish, then **Distribute Content** to the distribution point.

   > **While the content distributes:** Go on with the task sequence. The wizard only needs the objects, not finished distribution – the deployment in *Run it* does.

9. Software Library → Operating Systems → **Task Sequences** → Create Task Sequence → **Deploy Windows Autopilot for existing devices**:

   | Page | Setting | Value |
   |---|---|---|
   | Task sequence information | Name | `Autopilot for existing devices – Existing` |
   | Task sequence information | Boot image | the x64 boot image of the site |
   | Install Windows | Image package | `Windows 11 Enterprise` (imported above) |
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

## Let CL1 in

11. CL1 still runs Windows: read its corporate identifier in PowerShell on CL1:

   ```powershell
   Get-CimInstance -ClassName Win32_ComputerSystem | ForEach-Object { $_.Manufacturer, $_.Model, (Get-CimInstance -ClassName Win32_BIOS).SerialNumber -join ',' }
   ```

12. Save the output as one line, no header, in `C:\Win-AutoP\CL1-corporate.csv` on the lab host and upload it: Intune admin center → Devices → Device onboarding → Enrollment → **Corporate device identifiers** → Add → Upload CSV file → **Manufacturer, model, and serial number (Windows only)**.

   Without it, the block on personal devices from Lab 2.1 can stop the enrollment: Learn lists Autopilot for existing devices as *corporate, but blocked by the personal enrollment restriction* unless a corporate identifier matches.

13. Windows Autopilot → Devices → CL1: profile status must still be **Not assigned**. If a profile were assigned, OOBE would use it instead of the JSON.

## Run it

14. ConfigMgr console → Assets and Compliance → **Device Collections** → Create Device Collection `Autopilot existing – CL1`, limiting collection **All Systems**, direct rule **CL1**.
15. Deploy the task sequence to the collection: Purpose **Available**, make available to **Only Configuration Manager clients**, user experience **Show Task Sequence progress**. Distribute the content of all referenced packages if the wizard asks.
16. On CL1, sign in as User1. In **Software Center** → Operating Systems (refresh with Configuration Manager → Actions → **Machine Policy Retrieval & Evaluation Cycle** if nothing is listed) → `Autopilot for existing devices – Existing` → **Install** → confirm.

    > **While you wait (30–45 minutes):** Follow the task sequence steps. The device restarts into WinPE, wipes the disk, applies Windows, copies the JSON to `C:\Windows\Provisioning\Autopilot\` and runs Sysprep. Which of CL1's AD and ConfigMgr records will be stale after this lab?

17. CL1 restarts into OOBE. The pages of the profile are skipped, the work account page shows your branding. Sign in as **User1** and follow the enrollment status page to the desktop.

## Check the result

18. On CL1:

    ```powershell
    hostname
    dsregcmd /status | Select-String 'AzureAdJoined', 'DomainJoined', 'TenantName'
    Get-Content "$env:windir\Provisioning\Autopilot\AutopilotConfigurationFile.json"
    ```

    VERIFY: whether the JSON file is still there after OOBE.

19. Intune admin center → Devices → Windows: `EXS-xxxxx` with primary user User1. Windows Autopilot → Devices → CL1: **Associated Intune device** is filled.

### Checkpoint

- [ ] `hostname` returns `EXS-` plus five random characters
- [ ] `dsregcmd /status`: `AzureAdJoined : YES`, `DomainJoined : NO`
- [ ] CL1 is enrolled in Intune as corporate device with primary user User1
- [ ] CL1 stays a registered Autopilot device (from Lab 3.2) – after the next reset it runs Autopilot again
- [ ] You can name the stale records CL1 left behind

**Note:** The JSON file only makes the deployment available once. It doesn't register the device. A device that is reset later runs Autopilot again only if it is registered – CL1 is, since Lab 3.2. In production, register the device before or right after the migration (Learn: Windows Autopilot deployment for existing devices – Register device).

**Note:** CL1 left the domain, but its computer object in `OU=Cloud` and its ConfigMgr record stay. Clean them up in Lab 10.2.

**Note:** Microsoft recommends no software updates and no applications in this task sequence – they make it much longer. Install apps and updates from Intune after OOBE, the same way as on a new device.

<!-- Sources: Learn – Windows Autopilot deployment for existing devices tutorial steps 2-10 (modules, Connect-MgGraph scopes, Get-AutopilotProfile | ConvertTo-AutopilotConfigurationJSON, Set-Content -Encoding Ascii, package without program, TS wizard settings, replace Prepare Windows for Capture with Sysprep /oobe /reboot, assigned profile wins over JSON, JSON doesn't register); Identify devices as corporate-owned (existing devices row, CSV, PowerShell one-liner); Known issues (/generalize deletes the JSON). No Windows 11 image in the pod's ConfigMgr; source = prepared Windows 11 VHDX in C:\Files (Michael 2026-12-08). VHDX on the lab host, sysprepped (Michael 2026-12-08); copy into SCCM via Copy-VMFile (Hyper-V guest services). JSON path after OOBE; whether %RAND% name template is honored from the JSON. -->
