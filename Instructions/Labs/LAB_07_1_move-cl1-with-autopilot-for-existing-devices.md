---
title: 'Lab 7.1 – Move CL1 with Autopilot for existing devices'
lab:
    title: 'Lab 7.1 – Move CL1 with Autopilot for existing devices'
    module: 'Day 2 – Migrate, customize, operate'
---

# Lab 7.1 – Move CL1 with Autopilot for existing devices

**Estimated time:** 60 minutes

> **Draft:** This lab is new and has not been run in this environment yet. If a step behaves differently, tell the trainer.

**Goal:** Reinstall CL1 with a ConfigMgr task sequence that drops an Autopilot profile JSON, so it comes back as Entra joined Autopilot device.

**Why:** Windows 10 is out of support and the hybrid estate needs a way out: this is the wipe-and-load path from a ConfigMgr client to a cloud-native device.

1. Export the deployment profile as JSON (`Get-AutopilotProfile | ConvertTo-AutopilotConfigurationJSON`, WindowsAutopilotIntune module).
2. Create a package with `AutopilotConfigurationFile.json` and a task sequence *Windows Autopilot for existing devices*. VERIFY: Windows 11 OS image in the pod.
3. Deploy to a collection with CL1 only, run it, and follow OOBE as User1.
4. Check the result and register CL1 for Autopilot (the JSON does not register it).

### Checkpoint

- [ ] CL1 is Entra joined and enrolled, no longer domain joined
- [ ] CL1 is a registered Autopilot device (for the next reset)

**Note:** If the device is already registered and has a profile assigned, OOBE uses the assigned profile instead of the JSON (Learn: Windows Autopilot deployment for existing devices).
