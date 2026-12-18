---
title: 'Demo – Self-deploying mode'
---

# Demo – Self-deploying mode

**Estimated time:** 25 minutes

**Goal:** Show a userless deployment for a kiosk or shared device: no user sign-in in OOBE, the device authenticates with its TPM, only the device ESP runs.

**Why physical:** Self-deploying mode authenticates with TPM 2.0 and device attestation. On a VM – Hyper-V vTPM included – the device check fails with `0x800705B4` (timeout).

## Prepare

1. Physical device with TPM 2.0 (not in reduced functionality mode), wired network, registered for Autopilot. Set the group tag to `Kiosk` (Windows Autopilot → Devices → the device → group tag), and delete any old Intune device record of it first.
2. Entra admin center → Groups → New group: security, **Dynamic Device**, name `Autopilot-Kiosk`, rule:

   ```text
   (device.devicePhysicalIds -any (_ -eq "[OrderID]:Kiosk"))
   ```

3. Intune admin center → Windows Autopilot → Deployment profiles → Create profile → Windows PC. Name `Autopilot Kiosk SD`:

   | Setting | Value |
   |---|---|
   | Deployment mode | Self-Deploying |
   | Join to Microsoft Entra ID as | Microsoft Entra joined (only option) |
   | Microsoft Software License Terms | Hide |
   | Privacy settings | Hide |
   | User account type | Standard |
   | Language (Region) | Operating system default |
   | Automatically configure keyboard | Yes |
   | Apply device name template | Yes – {% raw %}`KIO-%RAND:5%`{% endraw %} |

   **Assignments** → Included groups → `Autopilot-Kiosk`. Then **Create**.

4. Devices → Enrollment → **Enrollment Status Page** → Create. Name `ESP-Kiosk`:

   | Setting | Value |
   |---|---|
   | Show app and profile configuration progress | Yes |
   | Show an error when installation takes longer than specified number of minutes | 60 |
   | Block device use until all apps and profiles are installed | Yes |
   | Block device use until required apps are installed if they are assigned to the user/device | All |

   **Assignments** → Included groups → `Autopilot-Kiosk`. Then **Create**.

5. Optional, to end on a real kiosk: a kiosk configuration (Devices → Configuration → Create → Windows 10 and later → Templates → **Kiosk**, single app Microsoft Edge, autologon) assigned to `Autopilot-Kiosk`.
6. Wait until the device shows profile status **Assigned** with `Autopilot Kiosk SD`.

## Run it

7. Boot the device into OOBE. Point out what doesn't happen: no work account page, no user name, no password – Entra join with the device identity from the TPM.
8. The ESP shows **Device preparation** and **Device setup**. There is no **Account setup** phase – there is no user.
9. The device ends at the sign-in screen (or in the kiosk app with autologon). Show in Intune: device `KIO-xxxxx`, no primary user, ownership corporate.
10. Discuss where it fits: kiosks, meeting room PCs, shared devices. User-targeted policies and apps only arrive when a user signs in.

## Reset for the next demo

11. Self-deploying devices don't re-enroll automatically either: Devices → All devices → the device → **Delete**, then reset. For device association, remove the group tag or deregister the device – a pre-associated device uses device preparation anyway.

<!-- Sources: Learn – Windows Autopilot self-deploying mode (requirements TPM 2.0 + attestation, 0x800705B4 on VMs incl. Hyper-V vTPM, delete device record before re-run, step by step); self-deploying tutorial workflow (device group, ESP, profile, deploy); Windows Autopilot device guidelines (TPM not in Reduced Functionality Mode); Learn education tutorial (self-deploying: no user credentials, device joined automatically). VERIFY: profile option list for Self-Deploying (Hide change account options not shown?), kiosk template labels, ownership shown as corporate. -->
