---
title: 'Demo – Device association'
---

# Demo – Device association

> **Draft:** Setup steps only, not run yet.

**Goal:** Show Autopilot device preparation with device association: export in OOBE, pre-associate in Intune, customized OOBE without the Personal/Work page, unique device name, monitoring.

### Setup

1. Physical device with TPM 2.0 and Windows 11 24H2 or 25H2 with **KB5120998** or later – VMs aren't supported. The network must reach `ztd.dds.microsoft.com` and `*.attest.azure.net` (attestation).
2. NTFS-formatted USB drive (FAT32 makes the export time out).
3. OOBE: Windows key five times → **Export device information**.
4. Device preparation policy `DP-Associated` (copy of `DP-UserDriven` from Lab 5.1, assigned to `DP-Users`), with the OOBE settings that only apply to associated devices:

   | Setting | Value |
   |---|---|
   | Language (Region) | English (United States) |
   | Keyboard | German |
   | Automatically accept the EULA | Yes |
   | Hide privacy settings | Yes |
   | Hide change account options | Yes |
   | Device name template | {% raw %}`DA-%RAND:5%`{% endraw %} (up to 63 characters) |
   | Desktop onboarding settings | Yes – Company Portal shows the remaining apps |

5. Intune admin center → Devices → Enrollment → **Device association** → Devices → Add: upload the CSV (one device per CSV), enter a unique **Associated device name**, optionally assign the policy directly to the device.
6. Boot the device into OOBE: no *personal or work* page (Pro too), no language/EULA/privacy pages, user signs in, name from the template.
7. Show the status in Devices → Enrollment → Device association → **Devices** and the deployment in the device preparation report.
8. Mention: instead of the CSV export, the community web app [Autopilot QR](https://autopilotqr.app/) ([source](https://github.com/Simsen/AutopilotQR), MIT) scans the QR code from OOBE (Windows key five times → *Scan QR code*) and pre-associates the device through Graph beta `importTenantAssociatedDevice` (community preview, not tested in this course).
9. To end: remove the association on the device with the PowerShell script from Learn – a reset alone doesn't remove it.

<!-- Sources: Learn – Device association overview, requirements, how-to (KB5120998, 24H2/25H2, TPM 2.0 physical only, endpoints, OOBE settings, Personal/Work page hidden incl. Pro, one device per CSV, removal script); What's new in Intune 2026-12 (unique associated device name, device-targeted policy, monitoring blade); Learn – Configure the desktop onboarding experience in Company Portal. VERIFY: exact field label "Associated device name" and the setting labels in the policy UI. -->
