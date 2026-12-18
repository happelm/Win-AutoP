---
title: 'Lab 9.1 – Climb the recovery ladder'
lab:
    title: 'Lab 9.1 – Climb the recovery ladder'
    module: 'Day 2 – Migrate, customize, operate'
---

# Lab 9.1 – Climb the recovery ladder

**Estimated time:** 90 minutes

> **Draft:** This lab is new and has not been run in this environment yet. If a step behaves differently, tell the trainer.

**Goal:** Recover CL3 three times, each time one rung higher: roll back with point-in-time restore, hand the device to User2 with Autopilot Reset, and rebuild Windows from the cloud – with the user's settings restored in OOBE.

**Why:** Each rung costs more time and removes more. Pick the lowest one that fixes the problem.

## Prepare CL3

1. Sign in to CL3 as User1. Start PowerShell with **Run as administrator** and enter your tenant admin – Global Administrators are local administrators on Entra joined devices:

   ```powershell
   reagentc.exe /info
   vssadmin list shadows
   ```

   **Windows RE status** must be **Enabled** – every rung in this lab runs in WinRE. If it shows Disabled, run `reagentc.exe /enable`. `vssadmin` lists the hourly restore points; Settings → System → **Restore** shows them with date and time.

2. Intune admin center → Devices → Windows → CL3 (`FIN-…`): note **Primary user**, **Enrolled date** and the Entra device ID. Under **Recovery keys** you find the BitLocker recovery key – you need it for the restore in Rung 1.

## Rung 1 – Point-in-time restore

3. Break CL3 a little – in the admin PowerShell create a file on the desktop and disable the print spooler:

   ```powershell
   Set-Content -Path "$env:PUBLIC\Desktop\After-restore-point.txt" -Value 'Created after the restore point'
   Stop-Service -Name Spooler -Force
   Set-Service -Name Spooler -StartupType Disabled
   ```
4. Settings → System → Recovery → **Advanced startup** → **Restart now**. In WinRE: **Troubleshoot** → **Point-in-time restore** → enter the BitLocker recovery key you noted in *Prepare CL3* → select the latest restore point → **Continue** → **Restore**.
5. CL3 boots back into Windows. Sign in as User1: `After-restore-point.txt` is gone and `Get-Service Spooler` shows **Running** again.

## Rung 2 – Autopilot Reset

6. Devices → Windows → CL3 → **…** (More) → **Autopilot Reset** → Yes. On CL3: Settings → Accounts → Access work or school → work account → Info → **Sync**. When Windows announces a restart in 45 minutes, restart CL3 right away (Start → Power → **Restart**); the reset takes 10–20 minutes.
7. When the sign-in page appears, sign in as **User2**. Then in Intune: **Primary user** is User2, **Enrolled date** and Entra device ID unchanged.

## Rung 3 – Cloud rebuild

8. On CL3 as User2: switch on dark mode (Settings → Personalization → Colors → **Dark**) and pick a background. Search Start for **Windows Backup** → **Back up**. Wait until the backup is done.
9. On the lab host give CL3 4 GB RAM – the Windows 11 minimum, otherwise Cloud rebuild fails with `0xC1900200`. This works while CL3 runs:

   ```powershell
   Set-VMMemory -VMName CL3 -StartupBytes 4GB
   ```

10. Settings → System → Recovery → **Rebuild this PC** → **Rebuild PC**, confirm with your tenant admin. In WinRE Cloud rebuild connects to the network and prepares. Choose **Remove files**, check build, edition and language, then **Continue**.

   > **While you wait (45–60 minutes):** Fill in the table in *Decide*. Don't turn off the VM.

11. CL3 comes back in OOBE and runs Autopilot with the `Finance` profile. Sign in as User2. On the restore page select the backup of CL3 → **Continue**.
12. On the desktop: dark mode and background are back. Settings → Accounts → **Windows backup** → **Restore summary** lists what came back. Intune: CL3 has a new **Enrolled date**, same device name pattern `FIN-…`.

## Decide

13. Fill in which rung you choose. Then compare with the answer.

    | Situation | Action |
    |---|---|
    | Yesterday's driver update broke the sound, the user has no time | |
    | Many PCs don't boot after a faulty update | |
    | Laptop goes from a leaver to a new hire, same department | |
    | Windows is damaged, a reset fails, nobody has a USB stick | |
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
| Windows damaged, no stick | **Cloud rebuild** – image and drivers from Windows Update, then Autopilot |
| Slow, full of OEM tools, same user | **Fresh Start** (optionally keep user data) |
| Sold or end of lease | **Wipe** (the protected option overwrites free space), then deregister in Windows Autopilot<br>**or Sanitize** (Cloud rebuild → *Remove & sanitize files*, or `DataSanitization.exe` in WinRE) where a policy requires a hardware erase |
| Personal device | **Retire** |
| Hybrid joined device | **Wipe** – Autopilot Reset doesn't support hybrid joined devices |

</details>

### Checkpoint

- [ ] Point-in-time restore brought back the spooler and removed the newer file
- [ ] After the Autopilot Reset User2 is primary user, Entra device ID unchanged
- [ ] After the Cloud rebuild CL3 ran Autopilot again and restored User2's settings in OOBE
- [ ] You can pick the lowest rung – or Fresh Start, Wipe, Retire – for a given situation

**Note:** Point-in-time restore is a preview and needs the BitLocker key; Cloud rebuild can't be started from Intune yet – only locally or by the Recovery CSP.

<!-- Sources: Learn – Point-in-time restore for Windows (VSS, 72 h, WinRE only in preview, BitLocker recovery key, vssadmin, Off by default on managed devices); Cloud rebuild (Settings > System > Recovery > Rebuild PC, WinRE Troubleshoot > Cloud rebuild, Remove files / Remove & sanitize files, target state screen, OOBE + Autopilot + Backup for Organizations after rebuild, CSP Execute not supported via custom OMA-URI, error codes 0x800704C6/0xc1900200/0xc1900224, power required); Windows settings backup and restore (Windows Backup app Back up, restore page in OOBE needs Entra join + user-driven Autopilot, restore summary under Settings > Accounts > Windows backup, ~1 h after restore); Windows Autopilot Reset (keeps join/enrollment, primary user removed on remote reset, not hybrid); Intune device actions (Fresh Start, Wipe incl. doWipeProtected overwrites free space, Retire); Windows device recovery framework (QMR). Task \Microsoft\Windows\Setup\PITRTask found on CL3 by Michael 2026-12-18. PITRTask has RunOnlyIfIdle (idle 2 min, wait 30 min): Start-ScheduledTask waits for idle and created nothing, Run in Task Scheduler and COM RunEx flag 2 (TASK_RUN_IGNORE_CONSTRAINTS) ignore the condition and create the point at once (Michael 2026-12-18, both tested). Lab 2026-12-18 (Michael): Cloud rebuild with 3 GB RAM failed 0xC1900200 (Learn: below Windows 11 minimum requirements), 4 GB hot-added fixed it. VERIFY on the pod: PITR restore point appears with a 60-min policy; UAC/admin needed for Rebuild PC; Cloud rebuild on Hyper-V (vTPM, WinRE network, drivers from WU) and its duration; restore summary label; whether Autopilot Reset keeps the PITR points. -->
