---
title: 'Lab 6.0 – Prepare the image and CL3'
lab:
    title: 'Lab 6.0 – Prepare the image and CL3'
    module: 'Day 2 – Migrate, customize, operate'
---

# Lab 6.0 – Prepare the image and CL3

**Estimated time:** 20 minutes

> **Draft:** This lab is new and has not been run in this environment yet. If a step behaves differently, tell the trainer.

**Goal:** Start the Windows 11 image capture for Lab 7.1 and switch on the recovery features for CL3 that Lab 9.1 needs.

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

   Capture and copy take 15–30 minutes – go on with CL3 meanwhile. Lab 7.1 imports the WIM. `Copy-VMFile` copies through the Hyper-V guest services, no network between host and pod needed.

## Prepare CL3 for Lab 9.1

2. Point-in-time restore isn't in the settings catalog yet. Intune admin center → Devices → Windows → Configuration → **Create** → New policy → Windows 10 and later → Templates → **Custom**. Name `CL3 Point-in-time restore`. Add four OMA-URI settings:

   | Name | OMA-URI | Data type | Value |
   |---|---|---|---|
   | Enable point-in-time restore | `./Vendor/MSFT/Recovery/PointInTimeRestore/EnablePointInTimeRestore` | Boolean | True |
   | Restore point frequency | `./Vendor/MSFT/Recovery/PointInTimeRestore/SetRestorePointFrequency` | Integer | 60 |
   | Restore point retention | `./Vendor/MSFT/Recovery/PointInTimeRestore/SetRestorePointRetention` | Integer | 1440 |
   | Maximum disk usage | `./Vendor/MSFT/Recovery/PointInTimeRestore/SetMaxDiskUsage` | Integer | 10240 |

   **Assignments** → Included groups → **Add groups** → `Autopilot-Finance`. Then **Create**.
3. Configuration → **Create** → New policy → Windows 10 and later → **Settings catalog**. Name `CL3 Windows Backup`. Search the settings picker for `Windows Backup`:

   | Setting | Value |
   |---|---|
   | Administrative Templates → Windows Components → Sync your settings → Enable Windows Backup | Enabled |

   **Assignments** → Included groups → **Add groups** → `Autopilot-Finance`. Then **Create**.
4. Devices → Device onboarding → Enrollment → **Windows Backup and Restore** → **Show restore page** = **On** → **Save**. This tenant-wide setting only reaches devices at enrollment – CL3 gets it when it enrolls again in Lab 9.1.
5. On CL3: Settings → Accounts → Access work or school → work account → Info → **Sync**. After a few minutes Settings → System → **Restore** shows point-in-time restore **On**.

### Checkpoint

- [ ] Point-in-time restore is On for CL3 and **Show restore page** is On in the tenant
- [ ] `C:\Files\Win11.wim` exists on the lab host and the copy into SCCM is running or finished

<!-- Sources: Point-in-time restore for Windows + Recovery CSP PointInTimeRestore (Enable, SetRestorePointFrequency/Retention in minutes, SetMaxDiskUsage 2048-51200 MB, Off by default on managed devices, 26100/26200.8737+); Windows settings backup and restore (Enable Windows Backup under Administrative Templates\Windows Components\Sync your settings, backup every 8 days or manual, Show restore page = tenant enrollment setting applied only at enrollment). Custom OMA-URI: community (Peter van der Woude, 'Configuring Point-in-time restore in Windows' – not yet in settings catalog, device page Settings > System > Restore); Learn CSP marks the PointInTimeRestore node Atomic Required. VERIFY: custom profile applies despite the atomic node; whether a 60-minute frequency is honored.; image capture: New-WindowsImage, Copy-VMFile (Hyper-V guest services); VHDX on the lab host, sysprepped (Michael 2026-12-08/18). -->
