---
title: 'Lab 5.1 – Deploy CL4 with device preparation'
lab:
    title: 'Lab 5.1 – Deploy CL4 with device preparation'
    module: 'Day 1 – Prepare, register, deploy'
---

# Lab 5.1 – Deploy CL4 with device preparation

**Estimated time:** 40 minutes

> **Draft:** This lab is new and has not been run in this environment yet. If a step behaves differently, tell the trainer.

**Goal:** Deploy CL4 with Windows Autopilot device preparation – no hash, no ESP – and compare what the user sees with Lab 4.1.

1. Create a device group owned by **Intune Provisioning Client** and a user group with User2.
2. Create a user-driven device preparation policy with up to 3 apps and the device group from step 1.
3. Add CL4 as Windows corporate identifier (manufacturer, model, serial number) – personal enrollment is blocked since Lab 2.1.
4. Restore CL4 to checkpoint `OOBE` and run OOBE as User2. Note every page OOBE shows – including whether it asks for personal or work use.
5. Check the device preparation deployment report in Intune.

### Checkpoint

- [ ] CL4 is Entra joined and in the device group
- [ ] The policy apps are installed
- [ ] You can name two things device preparation does better and two it cannot do (yet)

**Note:** Device association (TPM marker in UEFI, OOBE customization) needs a physical Windows 11 device with TPM 2.0 – VMs aren't supported. The trainer shows it as a demo.
