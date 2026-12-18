---
title: 'Lab 10.1 – Read the logs on a broken device'
lab:
    title: 'Lab 10.1 – Read the logs on a broken device'
    module: 'Day 2 – Migrate, customize, operate'
---

# Lab 10.1 – Read the logs on a broken device

**Estimated time:** 45 minutes

> **Draft:** This lab is new and has not been run in this environment yet. If a step behaves differently, tell the trainer.

**Goal:** CL3 stops in the Enrollment Status Page and Windows can't be used. Find the cause from the logs only – with Shift+F10 and community scripts loaded straight from the PowerShell Gallery.

## Plant the fault

CL3 waits in OOBE since Lab 9.1. If it doesn't, wipe it now (Devices → Windows → CL3 → **Wipe** → **Reset device and remove all data**) and plant the fault while it resets.

1. On the lab host, open **Windows PowerShell** as administrator and run:

   ```powershell
   PowerShell.exe -ExecutionPolicy Bypass -File 'C:\Win-AutoP\Win-AutoP-main\Labfiles\Troubleshooting\New-SmartAgentApp.ps1'
   ```

   Sign in with your admin account. The script builds the Win32 app **Smart Agent**, assigns it as required to `Autopilot-Finance` and adds it to the blocking apps of `ESP-Finance`. Don't look at the app in the Intune admin center – the logs tell you what's wrong.

2. When CL3 shows OOBE, sign in as **User1**. *Device setup* fails on the apps with the error message of `ESP-Finance`. Don't click **Reset device** or **Try again**.

## Load the community scripts

3. On the error page press **Shift+F10**. In the command prompt run `powershell.exe`, then:

   ```powershell
   Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass -Force
   Install-PackageProvider -Name NuGet -MinimumVersion 2.8.5.201 -Force
   New-Item -Path C:\ProgramData\Troubleshoot -ItemType Directory -Force
   Save-Script -Name Get-AutopilotDiagnosticsCommunity, Get-IntuneManagementExtensionDiagnostics -Repository PSGallery -Path C:\ProgramData\Troubleshoot -Force
   ```

   | Script | Author (community) | Shows |
   |---|---|---|
   | `Get-AutopilotDiagnosticsCommunity` | Andrew Taylor, based on Michael Niehaus' `Get-AutopilotDiagnostics` | Autopilot profile, ESP tracking: apps and policies with status |
   | `Get-IntuneManagementExtensionDiagnostics` | Petri Paavola | IME log timeline: Win32 apps and scripts with exit codes and errors; log viewer |

## Find the cause

4. Start with the Autopilot view:

   ```powershell
   C:\ProgramData\Troubleshoot\Get-AutopilotDiagnosticsCommunity.ps1
   ```

   Which profile did CL3 get, and which app in the ESP section isn't installed?

5. Follow that app into the Intune Management Extension logs:

   ```powershell
   C:\ProgramData\Troubleshoot\Get-IntuneManagementExtensionDiagnostics.ps1 -ShowErrorsSummary
   C:\ProgramData\Troubleshoot\Get-IntuneManagementExtensionDiagnostics.ps1 -ShowLogViewerUI
   ```

   In the log viewer, filter for the app name and read the lines around the install: exit code, then the detection result.

6. Check the device itself:

   ```powershell
   Get-ChildItem C:\ProgramData\Smart\Agent
   Get-Content C:\ProgramData\Microsoft\IntuneManagementExtension\Logs\AppWorkload.log | Select-String 'detect' | Select-Object -Last 20
   ```

7. Compare with the built-in tools – which one would have found it as fast?
    - **View diagnostics** on the error page (or **Ctrl+Shift+D**)
    - Event Viewer (`eventvwr.msc`) → Applications and Services Logs → Microsoft → Windows → **Provisioning-Diagnostics-Provider** → **Admin**
    - `mdmdiagnosticstool.exe -area Autopilot -cab C:\ProgramData\Troubleshoot\autopilot.cab`

## Record your result

8. Fill in:

   | Question | Your answer |
   |---|---|
   | Phase and ESP section that failed | |
   | App | |
   | Exit code of the install | |
   | What the IME logged after the install | |
   | What is on the disk | |
   | Root cause in one sentence | |
   | Tool and log line that showed it first | |

<details markdown="1">
<summary>Solution</summary>

The install script exits with 0 and writes `C:\ProgramData\Smart\Agent\agent.txt`. The detection rule looks for `agent.log` in the same folder. The IME logs the install as successful but the app as not detected afterwards, so the ESP counts the blocking app as failed. Fix: the detection rule – the app was fine.

</details>

### Checkpoint

- [ ] Both community scripts ran on CL3 from Shift+F10
- [ ] Root cause backed by a log line (exit code 0, not detected) and the file on the disk

<!-- Sources: Learn – Windows Autopilot troubleshooting FAQ (Shift+F10, diagnostics page, Ctrl+Shift+D, ModernDeployment-Diagnostics-Provider/Autopilot); Troubleshoot the Enrollment Status Page (blocking apps, error page buttons Reset device / Try again / Continue anyway, Provisioning-Diagnostics-Provider/Admin); Collect MDM logs (mdmdiagnosticstool -area -cab). Community: Get-AutopilotDiagnosticsCommunity 6.3 (Andrew Taylor, PowerShell Gallery 2025-05-27, GPL); Get-IntuneManagementExtensionDiagnostics 2.3 (Petri Paavola, README documents Shift+F10 + Save-Script to C:\ProgramData; -ShowErrorsSummary, -ShowLogViewerUI = Out-GridView; in ESP the HTML report isn't opened automatically). ESP-Finance (Lab 4.1): allow reset on failure Yes, use device on failure No, log collection Yes, Try again allowed. Script New-SmartAgentApp.ps1 untested: Graph beta win32LobApp + contentVersions + files + Azure blob blocks + commit (encryption info from Detection.xml), assign required, PATCH ESP selectedMobileAppIds. Save-Script -Force + NuGet provider ran in OOBE without prompt (Michael 2026-12-18, CL3). VERIFY: Out-GridView works in OOBE; exact IME detection line and error code (expected 0x87D1041C); IME log name AppWorkload.log; ESP PATCH with only selectedMobileAppIds accepted; runtime of wipe + ESP failure. -->
