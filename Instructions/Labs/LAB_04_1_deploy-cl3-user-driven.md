---
title: 'Lab 4.1 – Deploy CL3 user-driven'
lab:
    title: 'Lab 4.1 – Deploy CL3 user-driven'
    module: 'Day 1 – Prepare, register, deploy'
---

# Lab 4.1 – Deploy CL3 user-driven

**Estimated time:** 45 minutes

> **Draft:** This lab is new and has not been run in this environment yet. If a step behaves differently, tell the trainer.

**Goal:** Deploy CL3 as Entra joined device with a deployment profile, a naming template and an enrollment status page that blocks until the required app is installed.

1. Create a user-driven Microsoft Entra join deployment profile, naming template `FIN-%RAND:5%` (max 15 characters; Hyper-V serial numbers are too long for `%SERIAL%`), assign it to `Autopilot-Finance`.
2. Wait until CL3 shows the profile as **Assigned**.
3. Create an enrollment status page for `Autopilot-Finance` with one blocking app, the diagnostics page enabled and **Install Windows quality updates** set to **No** (lab time).
4. Restore CL3 to checkpoint `OOBE` and run OOBE as User1. Watch the device and account phases.
5. On the desktop, find the evidence: device name, `dsregcmd /status`, enrollment profile name in Intune.

### Checkpoint

- [ ] CL3 is Entra joined, enrolled and named by the template
- [ ] The blocking app was installed before the desktop appeared
- [ ] You can name the three ESP phases and what each one tracks

**Note:** New ESP profiles default **Install Windows quality updates** to Yes; it can add restarts and time (Learn: Windows Autopilot What's new).
