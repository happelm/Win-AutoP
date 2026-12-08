---
title: 'Lab 9.1 – Reset and repurpose CL3'
lab:
    title: 'Lab 9.1 – Reset and repurpose CL3'
    module: 'Day 2 – Migrate, customize, operate'
---

# Lab 9.1 – Reset and repurpose CL3

**Estimated time:** 35 minutes

> **Draft:** This lab is new and has not been run in this environment yet. If a step behaves differently, tell the trainer.

**Goal:** Hand CL3 from User1 to User2 with a remote Windows Autopilot Reset – no reinstall, no re-enrollment – and decide which device action fits which situation.

**Why:** A leaver's laptop must be ready for the next person in minutes, not hours. Autopilot Reset keeps the Entra join and the Intune enrollment and removes everything personal.

## Prepare CL3

1. Sign in to CL3 as User1. Create a file `Desktop\User1-was-here.txt` – it shows you later what the reset removed.
2. User1 is a standard user. Start PowerShell with **Run as administrator** and enter your tenant admin – Global Administrators are local administrators on Entra joined devices. Check the Windows Recovery Environment:

   ```powershell
   reagentc.exe /info
   ```

   **Windows RE status** must be **Enabled**. If it shows Disabled, run `reagentc.exe /enable` and check again. If WinRE can't be enabled (no `winre.wim` on the VM), tell the trainer – Autopilot Reset fails immediately without WinRE.

3. Intune admin center → Devices → Windows → CL3 (`FIN-…`): note **Device name**, **Primary user**, **Enrolled date** and the Entra device ID (Overview → Hardware or the Entra device link).

## Reset

4. Devices → Windows → CL3 → **…** (More) → **Autopilot Reset** → Yes. The action needs the Intune Administrator role and an Entra joined, Intune-managed device.
5. CL3 receives the action at its next check-in. To speed it up, on CL3 open Settings → Accounts → Access work or school → work account → Info → **Sync**. CL3 restarts into the reset.

   > **While you wait (10–20 minutes):** Fill in the table in step 9 – it's the discussion after the lab.

6. When CL3 shows the sign-in page again, sign in as **User2**. The device blocks until the MDM sync after the reset is complete.

## Check

7. On CL3 as User2:

   ```powershell
   hostname
   dsregcmd /status | Select-String 'AzureAdJoined', 'DeviceId'
   Test-Path "C:\Users\User1"
   ```

   Is the device name the same? Is the device ID the same as in step 3? Does User1's profile still exist?

8. Intune admin center → CL3: **Primary user** is User2, **Enrolled date** unchanged. Entra admin center → the device → **Owner** is User2. Company Portal arrives after sign-in – the ESP doesn't track required apps after an Autopilot Reset.

## Decide

9. Fill in which action you choose. Then compare with the answer.

   | Situation | Action |
   |---|---|
   | Laptop goes from a leaver to a new hire, same department | |
   | Device is sold or returned at the end of a lease | |
   | User keeps the device, but it's slow and full of OEM tools | |
   | Personal device, user leaves the company | |
   | Hybrid joined device must be rebuilt | |
   | Device should run the full Autopilot OOBE again with a new group tag | |

<details markdown="1">
<summary>Answer</summary>

| Situation | Action |
|---|---|
| Leaver to new hire | **Autopilot Reset** – keeps Entra join and enrollment, next sign-in becomes primary user |
| Sold or end of lease | **Wipe**, then deregister in Windows Autopilot – otherwise the next owner lands in your OOBE |
| Slow, full of OEM tools, same user | **Fresh Start** (optionally keep user data) |
| Personal device, user leaves | **Retire** – removes company data and management, keeps personal data |
| Hybrid joined device | **Wipe** – Autopilot Reset doesn't support hybrid joined devices |
| Full OOBE again with new group tag | change the group tag, wait for the new profile, then **Wipe** |

</details>

### Checkpoint

- [ ] CL3 keeps its Entra device ID and Intune enrollment
- [ ] User1's files are gone, User2 is the primary user and the Entra device owner
- [ ] You can choose between Autopilot Reset, Wipe, Fresh Start and Retire for a given situation

**Note:** A *remote* Autopilot Reset removes the primary user and the Entra device owner – the next user who signs in takes both. A *local* reset (**Ctrl+Win+R** on the lock screen, needs the policy *Autopilot Reset* = Allow in a device restrictions profile) doesn't update them; you change them by hand.

**Note:** After an Autopilot Reset, required apps aren't tracked on the enrollment status page – they install after sign-in (Learn: Windows Autopilot known issues).

<!-- Sources: Learn – Windows Autopilot Reset (what it keeps/removes, remote requires MDM + Entra joined + Intune Service Administrator, primary user and owner removed on remote reset, local reset policy DisableAutomaticReDeploymentCredentials / Autopilot Reset = Allow, not for hybrid, WinRE required, reagentc /enable, ERROR_NOT_SUPPORTED); known issues (ESP after reset). Device action recommendations: Learn – Remove devices by using wipe, retire, or manually unenrolling. VERIFY: device name after reset. -->
