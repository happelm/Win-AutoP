---
title: 'Lab 2.1 – Lock the front door'
lab:
    title: 'Lab 2.1 – Lock the front door'
    module: 'Day 1 – Prepare, register, deploy'
---

# Lab 2.1 – Lock the front door

**Estimated time:** 15 minutes

> **Draft:** This lab is new and has not been run in this environment yet. If a step behaves differently, tell the trainer.

**Goal:** Make sure only devices your organization knows can enroll: block personally owned Windows devices and decide who may join devices to Entra ID.

**Why:** Autopilot registration marks a device as corporate. Blocking personal enrollment turns that into a real gate – and later shows why device preparation needs corporate identifiers or device association.

1. Intune admin center → Devices → Enrollment → Windows → Device platform restriction: block **Personally owned** Windows (MDM) devices in the default restriction. VERIFY: current menu path.
2. Entra admin center → Devices → Device settings: check who may join devices to Microsoft Entra ID and the device limit per user.
3. Note which enrollment paths are now still open and which are closed.

### Checkpoint

- [ ] Personally owned Windows devices are blocked
- [ ] You can name the two ways to mark a Windows device as corporate (Autopilot registration, corporate identifiers) – and the third for device preparation (device association)
