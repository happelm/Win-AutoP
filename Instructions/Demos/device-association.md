---
title: 'Demo – Device association'
---

# Demo – Device association

> **Draft:** Setup steps only, not run yet.

**Goal:** Show Autopilot device preparation with device association: export in OOBE, pre-associate in Intune, OOBE customization, Personal/Work page hidden.

### Setup

1. Physical Windows 11 device with TPM 2.0 – VMs aren't supported.
2. NTFS-formatted USB drive (FAT32 makes the export time out).
3. OOBE: Windows key five times → **Export device information**.
4. Intune admin center → Devices → Enrollment → Device association → Devices → Add: upload the CSV (one device per CSV at this time) and assign a device preparation policy.
5. To end: remove the association on the device with the PowerShell script from Learn – a reset alone doesn't remove it.
