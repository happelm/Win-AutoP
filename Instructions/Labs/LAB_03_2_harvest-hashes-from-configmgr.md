---
title: 'Lab 3.2 – Harvest hashes from ConfigMgr'
lab:
    title: 'Lab 3.2 – Harvest hashes from ConfigMgr'
    module: 'Day 1 – Prepare, register, deploy'
---

# Lab 3.2 – Harvest hashes from ConfigMgr

**Estimated time:** 20 minutes

> **Draft:** This lab is new and has not been run in this environment yet. If a step behaves differently, tell the trainer.

**Goal:** Get the hardware hash of CL1 without touching the device – from the ConfigMgr hardware inventory – and register it.

**Why:** This is how existing fleets get into Autopilot at scale, and the bridge from SCMI.

1. ConfigMgr console → Monitoring → Reporting → Reports → Hardware - General: run **Windows Autopilot Device Information** and export it as CSV. VERIFY: reporting services point in the pod.
2. Compare the CSV columns with the Autopilot import format and clean the file if needed.
3. Import the CSV in Intune (Windows Autopilot → Devices → Import) with group tag `Existing`.

### Checkpoint

- [ ] CL1 is listed as a Windows Autopilot device
- [ ] You know which ConfigMgr data the report needs (hardware inventory)
