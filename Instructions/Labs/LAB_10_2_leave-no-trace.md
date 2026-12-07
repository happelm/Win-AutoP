---
title: 'Lab 10.2 – Leave no trace'
lab:
    title: 'Lab 10.2 – Leave no trace'
    module: 'Day 2 – Migrate, customize, operate'
---

# Lab 10.2 – Leave no trace

**Estimated time:** 15 minutes

> **Draft:** This lab is new and has not been run in this environment yet. If a step behaves differently, tell the trainer.

**Goal:** Remove your devices from Autopilot and Intune so the next course can use the VMs.

**Why:** Pods are reused. A hash that stays registered in your tenant sends the next participant's VM into your profile.

1. Delete CL1, CL3, CL4 in Intune (All devices).
2. Deregister them in Windows Autopilot → Devices (one-step removal).
3. Check that the Entra device objects are gone or delete them.

### Checkpoint

- [ ] No Autopilot device left in your tenant
