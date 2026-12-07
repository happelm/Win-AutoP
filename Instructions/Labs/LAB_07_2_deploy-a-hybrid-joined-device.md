---
title: 'Lab 7.2 – Deploy a hybrid joined device'
lab:
    title: 'Lab 7.2 – Deploy a hybrid joined device'
    module: 'Day 2 – Migrate, customize, operate'
---

# Lab 7.2 – Deploy a hybrid joined device

**Estimated time:** 45 minutes · *optional*

> **Draft:** This lab is new and has not been run in this environment yet. If a step behaves differently, tell the trainer.

**Goal:** Deploy one device user-driven with Microsoft Entra hybrid join – to understand the moving parts, not to recommend it.

**Why:** Microsoft doesn't recommend hybrid join for new devices, also not via Autopilot. Many customers still ask for it.

1. Install the Intune Connector for Active Directory on SRV1 and allow it to create computer objects in `OU=Cloud\Autopilot`. VERIFY: OU name.
2. Create a domain join configuration profile and a user-driven hybrid join deployment profile.
3. Deploy a device in OOBE with line of sight to DC1 and sign in as User2. VERIFY: which VM (CL4 after wipe).
4. Trace the ODJ blob: connector log, computer object, `dsregcmd /status`.

### Checkpoint

- [ ] The device is domain joined and hybrid joined
- [ ] You can name where the ODJ blob comes from and why the device needs line of sight to a DC
