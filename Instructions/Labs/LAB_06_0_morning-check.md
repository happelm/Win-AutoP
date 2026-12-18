---
title: 'Lab 6.0 – Morning check'
lab:
    title: 'Lab 6.0 – Morning check'
    module: 'Day 2 – Migrate, customize, operate'
---

# Lab 6.0 – Morning check

**Estimated time:** 20 minutes

> **Draft:** This lab is new and has not been run in this environment yet. If a step behaves differently, tell the trainer.

**Goal:** Confirm that CL3, CL4 and CL5 are healthy, that CL1 is still untouched, and switch on the recovery features for CL3 that Lab 9.1 needs.

1. Intune admin center → Devices → Windows → **Windows devices**. For `FIN-xxxxx` (CL3), CL4 and `AT-xxxxx` (CL5) note **Last check-in**, **Compliance**, **Ownership** and **Primary user**.
2. Windows Autopilot → **Devices**: four registrations – CL3 (`Finance`, profile assigned), CL5 (`Austria`, profile assigned), CL1 (`Existing`, not assigned), and no entry for CL4. Why is CL4 missing?
3. ConfigMgr console → Assets and Compliance → Devices: CL1 is a client (**Client** = Yes) and not co-managed. Intune lists no device CL1.
4. On CL3, sign in as User1 and open **Company Portal** → Devices: the device shows as managed by your organization. Open Settings → Accounts → Access work or school → the work account → **Info** → **Sync**.

## Prepare CL3 for Lab 9.1

5. Intune admin center → Devices → Windows → Configuration → **Create** → Windows 10 and later → **Settings catalog**. Name `CL3 Recovery and backup`. Search the settings picker for `point-in-time` and `Windows Backup`:

   | Setting | Value |
   |---|---|
   | Recovery → Point-in-time restore → Enable point-in-time restore | True |
   | Recovery → Point-in-time restore → Restore point frequency (minutes) | 60 |
   | Recovery → Point-in-time restore → Restore point retention (minutes) | 1440 |
   | Recovery → Point-in-time restore → Maximum disk usage (MB) | 10240 |
   | Administrative Templates → Windows Components → Sync your settings → Enable Windows Backup | Enabled |

   **Assignments** → Included groups → **Add groups** → `Autopilot-Finance`. Then **Create**.
6. Devices → Device onboarding → Enrollment → **Windows Backup and Restore** → **Show restore page** = **On** → **Save**. This tenant-wide setting only reaches devices at enrollment – CL3 gets it when it enrolls again in Lab 9.1.
7. On CL3: Settings → Accounts → Access work or school → work account → Info → **Sync**. After a few minutes Settings → System → Recovery → **Point-in-time restore** shows **On**.

### Checkpoint

- [ ] CL3, CL4 and CL5 checked in during the last hours and are corporate devices
- [ ] CL1 is registered in Autopilot with group tag `Existing`, still a ConfigMgr client and not in Intune
- [ ] You can explain why CL4 has no Autopilot registration
- [ ] Point-in-time restore is On for CL3 and **Show restore page** is On in the tenant

<details markdown="1">
<summary>Answer: why CL4 has no registration</summary>

Device preparation doesn't register the hardware hash. CL4 was let in by its corporate identifier, the policy came with User2. After a reset CL4 runs device preparation again only if User2 (or another user in `DP-Users`) signs in – nothing ties the hardware to your tenant. Device association (trainer demo) closes that gap.

</details>

<!-- Sources: Learn – Device preparation overview (no hardware hash registration), Identify devices as corporate-owned. Point-in-time restore for Windows + Recovery CSP PointInTimeRestore (Enable, SetRestorePointFrequency/Retention in minutes, SetMaxDiskUsage 2048-51200 MB, Off by default on managed devices, 26100/26200.8737+); Windows settings backup and restore (Enable Windows Backup under Administrative Templates\Windows Components\Sync your settings, backup every 8 days or manual, Show restore page = tenant enrollment setting applied only at enrollment). VERIFY: settings catalog names for the Recovery CSP (Learn documents the CSP, not the catalog labels); whether a 60-minute frequency is honored. -->
