---
title: 'Lab 9.1 – Climb the recovery ladder'
lab:
    title: 'Lab 9.1 – Climb the recovery ladder'
    module: 'Day 2 – Migrate, customize, operate'
---

# Lab 9.1 – Climb the recovery ladder

**Estimated time:** 90 minutes

> **Draft:** This lab is new and has not been run in this environment yet. If a step behaves differently, tell the trainer.

**Goal:** Recover with three actions: roll CL3 back with point-in-time restore, hand CL3 to User2 with Autopilot Reset, and rebuild CL5 from the cloud – with the user's settings restored in OOBE. The rebuild runs on CL5 while you reset CL3.

**Why:** Each action costs more time and removes more. Pick the lightest one that fixes the problem.

## Prepare CL3

1. Sign in to CL3 as User1. Start PowerShell with **Run as administrator** and enter your tenant admin – Global Administrators are local administrators on Entra joined devices:

   ```powershell
   reagentc.exe /info
   vssadmin list shadows
   ```

   **Windows RE status** must be **Enabled** – all recovery actions in this lab run in WinRE. If it shows Disabled, run `reagentc.exe /enable`. `vssadmin` lists the hourly restore points; Settings → System → **Restore** shows them with date and time.

2. Intune admin center → Devices → Windows → CL3 (`FIN-…`): note **Primary user**, **Enrolled date** and the Entra device ID. Under **Recovery keys** you find the BitLocker recovery key – you need it for the point-in-time restore.

## Point-in-time restore on CL3

3. Break CL3 a little – in the admin PowerShell create a file on the desktop and disable the print spooler:

   ```powershell
   Set-Content -Path "$env:PUBLIC\Desktop\After-restore-point.txt" -Value 'Created after the restore point'
   Stop-Service -Name Spooler -Force
   Set-Service -Name Spooler -StartupType Disabled
   ```
4. Settings → System → Recovery → **Advanced startup** → **Restart now**. In WinRE: **Troubleshoot** → **Point-in-time restore** → enter the BitLocker recovery key you noted in *Prepare CL3* → select the latest restore point → **Continue** → **Restore**.
5. CL3 boots back into Windows. Sign in as User1: `After-restore-point.txt` is gone and `Get-Service Spooler` shows **Running** again.

## Start the Cloud rebuild on CL5

6. On CL5 as User2: switch on dark mode (Settings → Personalization → Colors → **Dark**) and pick a background. Search Start for **Windows Backup** → **Back up**. Wait until the backup is done.
7. Settings → System → Recovery → **Advanced startup** → **Restart now**. In WinRE: **Troubleshoot** → **Cloud rebuild**. Cloud rebuild connects to the network and prepares. Choose **Remove files**, check build, edition and language, then **Continue**. The rebuild takes 45–60 minutes – go on with the Autopilot Reset on CL3. Don't turn off CL5.

## Autopilot Reset on CL3

8. Devices → Windows → CL3 → **…** (More) → **Autopilot Reset** → Yes. On CL3: Settings → Accounts → Access work or school → work account → Info → **Sync**. When Windows announces a restart in 45 minutes, restart CL3 right away (Start → Power → **Restart**); the reset takes 10–20 minutes.
9. When the sign-in page appears, sign in as **User2**. Then in Intune: **Primary user** is User2, **Enrolled date** and Entra device ID unchanged.
10. Prepare CL3 for Lab 10.1: Devices → Windows → CL3 → **Wipe** → **Reset device and remove all data** → confirm. CL3 comes back to OOBE after 15 to 30 minutes – leave it there.

## Finish the Cloud rebuild on CL5

11. CL5 comes back in OOBE and runs Autopilot with the `Austria` profile. Sign in as User2. On the restore page select the backup of CL5 → **Continue**.
12. On the desktop: dark mode and background are back. Settings → Accounts → **Windows backup** → **Restore summary** lists what came back. Intune: CL5 has a new **Enrolled date**, same device name pattern `AT-…`.

## Decide

13. Fill in which action you choose – the tree in the [Appendix](../Appendix.html#recovery-actions--where-the-paths-split) helps. Then compare with the answer.

    | Situation | Action |
    |---|---|
    | Yesterday's driver update broke the sound, the user has no time | |
    | Many PCs don't boot after a faulty update | |
    | Laptop goes from a leaver to a new hire, same department | |
    | Windows is damaged, a reset fails, nobody has a USB stick | |
    | Windows Update fails again and again, apps and files must stay | |
    | User keeps the device, but it's slow and full of OEM tools | |
    | Device is sold or returned at the end of a lease | |
    | Personal device, user leaves the company | |
    | Hybrid joined device must be rebuilt | |

<details markdown="1">
<summary>Answer</summary>

| Situation | Action |
|---|---|
| Driver update yesterday | **Point-in-time restore** – minutes, everything from the last 72 hours at most is rolled back |
| Many PCs don't boot | **Quick machine recovery** – WinRE fetches the fix from Windows Update |
| Leaver to new hire | **Autopilot Reset** – keeps Entra join and enrollment |
| Windows damaged, no stick | **Cloud rebuild** from WinRE – image and drivers from Windows Update, then Autopilot |
| Windows Update fails, keep apps | **Reinstall now** (Settings → System → Recovery → *Fix problems using Windows Update*) – repairs Windows from Windows Update, apps, files and settings stay. Hidden when updates are managed by policy – then **Fresh Start** keeping user data |
| Slow, full of OEM tools, same user | **Fresh Start** keeping user data – push-button reset with the preinstalled apps left out |
| Sold or end of lease | **Wipe** (the protected option overwrites free space), then deregister in Windows Autopilot<br>**or Sanitize** (Cloud rebuild → *Remove & sanitize files*, or `DataSanitization.exe` in WinRE) where a policy requires a hardware erase |
| Personal device | **Retire** |
| Hybrid joined device | **Wipe** – Autopilot Reset doesn't support hybrid joined devices |

</details>

### Checkpoint

- [ ] Point-in-time restore brought back the spooler and removed the newer file
- [ ] After the Autopilot Reset User2 is primary user, Entra device ID unchanged
- [ ] After the Cloud rebuild CL5 ran Autopilot again and restored User2's settings in OOBE
- [ ] CL3 waits in OOBE for Lab 10.1
- [ ] You can pick the lightest action – restore, Reinstall now, reset, rebuild, Fresh Start, Wipe, Retire – for a given situation

**Note:** Point-in-time restore is a preview and needs the BitLocker key; Cloud rebuild can't be started from Intune yet – only locally or by the Recovery CSP.

<!-- Sources: Learn – Point-in-time restore for Windows (VSS, 72 h, WinRE only in preview, BitLocker recovery key, vssadmin, Off by default on managed devices); Cloud rebuild (Settings > System > Recovery > Rebuild PC, WinRE Troubleshoot > Cloud rebuild, Remove files / Remove & sanitize files, target state screen, OOBE + Autopilot + Backup for Organizations after rebuild, CSP Execute not supported via custom OMA-URI, error codes 0x800704C6/0xc1900200/0xc1900224, power required); Windows settings backup and restore (Windows Backup app Back up, restore page in OOBE needs Entra join + user-driven Autopilot, restore summary under Settings > Accounts > Windows backup, ~1 h after restore); Windows Autopilot Reset (keeps join/enrollment, primary user removed on remote reset, not hybrid); Intune device actions (Fresh Start, Wipe incl. doWipeProtected overwrites free space, Retire); Windows device recovery framework (QMR). Task \Microsoft\Windows\Setup\PITRTask found on CL3 by Michael 2026-12-18. PITRTask has RunOnlyIfIdle (idle 2 min, wait 30 min): Start-ScheduledTask waits for idle and created nothing, Run in Task Scheduler and COM RunEx flag 2 (TASK_RUN_IGNORE_CONSTRAINTS) ignore the condition and create the point at once (Michael 2026-12-18, both tested). Lab 2026-12-18 (Michael): Cloud rebuild on CL3 with 3 GB RAM failed 0xC1900200 (Learn: below Windows 11 minimum requirements); with 4 GB hot-added it installed and then failed 0x8007000E (ERROR_OUTOFMEMORY, not on the Learn error list) -> Cloud rebuild moved to CL5 (6 GB, Lab 0.1), in parallel with the Autopilot Reset; CL3 wiped right after the reset for Lab 10.1. Michael: no 'rung' wording. Lab 2026-12-19 (Michael): on CL5 (6 GB, current LCU) Settings showed no Rebuild PC, WinRE Troubleshoot > Cloud rebuild worked and ended in Autopilot OOBE -> lab starts it from WinRE. Reinstall now hidden when updates are managed by policy (Learn – Perform an in-place upgrade for Windows client VMs in Azure). VERIFY: Windows Backup on by default on the CL5 image. VERIFY on the pod: PITR restore point appears with a 60-min policy; Cloud rebuild on Hyper-V (vTPM, WinRE network, drivers from WU) and its duration; restore summary label; whether Autopilot Reset keeps the PITR points. -->
