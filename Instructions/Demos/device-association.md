---
title: 'Demo – Device association'
---

# Demo – Device association

**Estimated time:** 30 minutes

**Goal:** Show Autopilot device preparation with device association: export in OOBE, pre-associate in Intune, a customized OOBE without the *personal or work* page, a unique device name and the monitoring list.

**Why physical:** Device association writes a TPM-backed tenant marker into UEFI. It needs a physical Windows 11 device with TPM 2.0 – VMs aren't supported.

## Prepare

1. Physical device with TPM 2.0 and Windows 11 24H2 or 25H2 with **KB5120998** or later. The network must reach `ztd.dds.microsoft.com` and `*.attest.azure.net` (attestation).
2. USB drive with a single NTFS partition – FAT32 makes the export time out.
3. If the device is still registered for Windows Autopilot from the other demos: that's fine – a pre-associated device uses its device preparation policy. Delete its old Intune device record.
4. Intune admin center → Devices → Enrollment → **Device preparation policies** → Create, a copy of `DP-UserDriven` from Lab 5.1 named `DP-Associated`, device group `DP-Devices`, assigned to `DP-Users`. The OOBE settings that only apply to associated devices:

   | Setting | Value |
   |---|---|
   | Language (Region) | English (United States) |
   | Keyboard | German |
   | Automatically accept the EULA | Yes |
   | Hide privacy settings | Yes |
   | Hide change account options | Yes |
   | Device name template | {% raw %}`DA-%RAND:5%`{% endraw %} (up to 63 characters) |
   | Desktop onboarding settings | Yes – Company Portal shows the remaining apps |

## Export and pre-associate

5. Boot the device into OOBE and stop at the region page. Press the **Windows** key five times – the Autopilot menu offers **Scan QR code** and **Export device information**.
6. Insert the USB drive → **Export device information**. The DeviceLink CSV lands on the drive. Leave the device in the menu.
7. Intune admin center → Devices → Enrollment → **Device association** → Devices → **Add** → upload the CSV (one device per CSV) → enter a unique **Associated device name** → on **Assign device preparation policy** select `DP-Associated` → **Add**. State: **Pre-associated**.
8. On the device select **Next** in the Autopilot menu – the device finds its pre-association record and shows **Association complete**. In Intune the state changes to **Associated**.

   Alternative without USB drive: on the phone open the [Autopilot companion](../../Toolbox/Companion/autopilot-companion.html) → **Scan barcode** → scan the menu's **Scan QR code** screen → select `DP-Associated` (**Load policies**) → **Pre-associate**. It uses the undocumented Graph beta call `importTenantAssociatedDevice`, ported from the community app [Autopilot QR](https://autopilotqr.app/) ([source](https://github.com/Simsen/AutopilotQR), MIT). No associated device name – the name template of the policy applies.

## Deploy

9. Continue OOBE: no *personal or work* page (on Pro too), no language, EULA or privacy pages. User2 signs in; the device preparation progress runs; the device is named from the template.
10. Desktop onboarding: Company Portal opens and shows the remaining apps.
11. Show the device in Devices → Enrollment → Device association → **Devices** and the deployment in the **Windows Autopilot device preparation deployments** report. The device is corporate-owned without a corporate identifier.

## Clean up

12. The association lives in UEFI and survives a reset and a reinstall. Only when the device leaves the tenant for good: unenroll it, clear the four `DeviceLink*` UEFI variables (namespace `{B3DE75DA-819C-4FD5-9F01-C3D49E8CBBD7}`) on the device, then delete it from the Device association list. For the next course, keep the association.

<!-- Sources: Learn – Device association overview (lifecycle pre-associate / associate / remove, UEFI marker), requirements and FAQ (KB5120998, 24H2/25H2, TPM 2.0 physical only, no VMs, endpoints, corporate-owned without corporate identifiers, DeviceLink CSV from diagnostics), Associate devices tutorial (Windows key x5 menu Scan QR code / Export device information, NTFS, Add -> Import CSV -> Assign device preparation policy, one device per CSV, Next -> Association complete, states Pre-associated/Associated/Pending removal), Lifecycle management (registered Autopilot device: association takes precedence; reset doesn't remove), Remove association (DeviceLink UEFI variables, delete from list), Troubleshooting FAQ (FAT32 export timeout); What's new in Intune 2026-12 (unique associated device name, device-targeted policy, monitoring); Configure desktop onboarding in Company Portal. VERIFY: exact label "Associated device name"; report name in the current portal. -->
