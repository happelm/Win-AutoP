---
title: 'Lab 6.0 – Prepare the image and CL3'
lab:
    title: 'Lab 6.0 – Prepare the image and CL3'
    module: 'Day 2 – Migrate, customize, operate'
---

# Lab 6.0 – Prepare the image and CL3

**Estimated time:** 20 minutes

> **Draft:** This lab is new and has not been run in this environment yet. If a step behaves differently, tell the trainer.

**Goal:** Start the Windows 11 image capture for Lab 7.1 and switch on point-in-time restore and the restore page for CL3 that Lab 9.1 needs.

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

2. Restore point frequency and retention only apply on Windows Enterprise. Entra admin center → Users → User1 → **Licenses**: User1 needs a license with Windows Enterprise E3/E5 (included in Microsoft 365 E3/E5, not in EMS). If it's missing, assign Windows 11 Enterprise E3 – CL3 switches to Enterprise by subscription activation while User1 is signed in.
3. Point-in-time restore isn't in the settings catalog yet – a script creates the custom profile `CL3 Point-in-time restore` and assigns it to `Autopilot-Finance`. On the lab host, start **Windows PowerShell** and sign in with your tenant admin when asked:

   ```powershell
   PowerShell.exe -ExecutionPolicy Bypass -File 'C:\Win-AutoP\Win-AutoP-main\Labfiles\Recovery\New-PointInTimeRestoreProfile.ps1'
   ```

   Intune admin center → Devices → Windows → Configuration → `CL3 Point-in-time restore`: four OMA-URI settings under `./Vendor/MSFT/Recovery/PointInTimeRestore` (enable, frequency 60 min, retention 1440 min, max disk 10240 MB).
4. Devices → Device onboarding → Enrollment → **Windows Backup and Restore** → **Show restore page** = **On** → **Save**. This tenant-wide setting only reaches devices at enrollment – CL3 gets it when it enrolls again in Lab 9.1.
5. On CL3: Settings → Accounts → Access work or school → work account → Info → **Sync**. After a few minutes Settings → System → **Restore** shows point-in-time restore **On** with a frequency of 60 minutes; the first restore point follows shortly after.

### Checkpoint

- [ ] Point-in-time restore is On for CL3 and **Show restore page** is On in the tenant
- [ ] `C:\Files\Win11.wim` exists on the lab host and the copy into SCCM is running or finished

<!-- Sources: Point-in-time restore for Windows + Recovery CSP PointInTimeRestore (Enable, SetRestorePointFrequency/Retention in minutes, SetMaxDiskUsage 2048-51200 MB, Off by default on managed devices, 26100/26200.8737+); Windows settings backup and restore (backup default-on from 26H2 – no Enable Windows Backup policy needed, Michael 2026-12-18; Show restore page = tenant enrollment setting applied only at enrollment). Script New-PointInTimeRestoreProfile.ps1 (Graph v1.0 windows10CustomConfiguration + assign, untested). Custom OMA-URI: community (Peter van der Woude, 'Configuring Point-in-time restore in Windows' – not yet in settings catalog, device page Settings > System > Restore); Learn CSP marks the PointInTimeRestore node Atomic Required. Edition conflict: Learn PITR page (configuration table) says frequency + retention Enterprise only (On/Off + disk limit Home/Pro/Enterprise), Recovery CSP lists Pro/Enterprise/Education for all nodes – lab is Enterprise via Windows E3 subscription activation, so not blocking. Learn page lists frequency 4–24 h only. Lab 2026-12-18 (Michael): custom profile applies despite the atomic node, no PolicyManager keys (own CSP); without Windows Enterprise frequency + retention fail with event 454 0x86000011 (command not allowed), after assigning Windows 11 E3 the 60 min show in Settings; first restore point ~6 min after the policy. VERIFY: whether a 60-minute frequency is honored.; image capture: New-WindowsImage, Copy-VMFile (Hyper-V guest services); VHDX on the lab host, sysprepped (Michael 2026-12-08/18). -->
