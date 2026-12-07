---
title: 'Lab 8.1 – Brand the OOBE'
lab:
    title: 'Lab 8.1 – Brand the OOBE'
    module: 'Day 2 – Migrate, customize, operate'
---

# Lab 8.1 – Brand the OOBE

**Estimated time:** 30 minutes

> **Draft:** This lab is new and has not been run in this environment yet. If a step behaves differently, tell the trainer.

**Goal:** Package Michael Niehaus' AutopilotBranding (community) as Win32 app, make it a blocking app in the ESP and redeploy CL3.

1. Download the current release from <https://github.com/mtniehaus/AutopilotBranding> and review `config.xml`.
2. Package it with the Win32 Content Prep Tool and create the Win32 app (install in system context).
3. Add it as blocking app to the ESP of Lab 4.1.
4. Restore CL3 to checkpoint `OOBE` and redeploy. Compare the desktop with the first run.

### Checkpoint

- [ ] The branding app installs during the device phase
- [ ] At least three customizations are visible on CL3

**Community:** AutopilotBranding is a community project by Michael Niehaus, not a Microsoft product.
