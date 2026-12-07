---
title: 'Lab 3.1 – Register CL3 from OOBE'
lab:
    title: 'Lab 3.1 – Register CL3 from OOBE'
    module: 'Day 1 – Prepare, register, deploy'
---

# Lab 3.1 – Register CL3 from OOBE

**Estimated time:** 20 minutes

> **Draft:** This lab is new and has not been run in this environment yet. If a step behaves differently, tell the trainer.

**Goal:** Upload the hardware hash of CL3 straight from OOBE, with a group tag, and build a dynamic group that catches it.

1. Start CL3. At the first OOBE page press **Shift+F10** and run `Get-WindowsAutopilotInfo -Online` with group tag `Finance` (script from the PowerShell Gallery). Sign in with your tenant admin and consent on first use.
2. Intune admin center → Devices → Enrollment → Windows → Windows Autopilot → Devices: wait until CL3 shows up (select **Sync** if needed).
3. Create a dynamic device group `Autopilot-Finance` with a rule on the group tag (`devicePhysicalIds` contains `[OrderID]:Finance`).
4. Leave CL3 in OOBE.

### Checkpoint

- [ ] CL3 is listed as a Windows Autopilot device with group tag `Finance`
- [ ] `Autopilot-Finance` contains the CL3 Entra device object

**Note:** Microsoft recommends hash upload through Intune only for testing and limited scenarios; production devices come registered from the OEM or partner (Learn: Manually register devices with Windows Autopilot).

**Note:** On Windows 11 the Diagnostics page in OOBE (**Ctrl+Shift+D**) can also export the hash to a drive.
