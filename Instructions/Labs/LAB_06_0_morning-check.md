---
title: 'Lab 6.0 – Morning check'
lab:
    title: 'Lab 6.0 – Morning check'
    module: 'Day 2 – Migrate, customize, operate'
---

# Lab 6.0 – Morning check

**Estimated time:** 10 minutes

> **Draft:** This lab is new and has not been run in this environment yet. If a step behaves differently, tell the trainer.

**Goal:** Confirm that CL3, CL4 and CL5 are healthy, that CL1 is still untouched, and that the night changed nothing you didn't expect.

1. Intune admin center → Devices → Windows → **Windows devices**. For `FIN-xxxxx` (CL3), CL4 and `AT-xxxxx` (CL5) note **Last check-in**, **Compliance**, **Ownership** and **Primary user**.
2. Windows Autopilot → **Devices**: four registrations – CL3 (`Finance`, profile assigned), CL5 (`Austria`, profile assigned), CL1 (`Existing`, not assigned), and no entry for CL4. Why is CL4 missing?
3. ConfigMgr console → Assets and Compliance → Devices: CL1 is a client (**Client** = Yes) and not co-managed. Intune lists no device CL1.
4. On CL3, sign in as User1 and open **Company Portal** → Devices: the device shows as managed by your organization. Open Settings → Accounts → Access work or school → the work account → **Info** → **Sync**.

### Checkpoint

- [ ] CL3, CL4 and CL5 checked in during the last hours and are corporate devices
- [ ] CL1 is registered in Autopilot with group tag `Existing`, still a ConfigMgr client and not in Intune
- [ ] You can explain why CL4 has no Autopilot registration

<details markdown="1">
<summary>Answer: why CL4 has no registration</summary>

Device preparation doesn't register the hardware hash. CL4 was let in by its corporate identifier, the policy came with User2. After a reset CL4 runs device preparation again only if User2 (or another user in `DP-Users`) signs in – nothing ties the hardware to your tenant. Device association (trainer demo) closes that gap.

</details>

<!-- Sources: Learn – Device preparation overview (no hardware hash registration), Identify devices as corporate-owned. -->
