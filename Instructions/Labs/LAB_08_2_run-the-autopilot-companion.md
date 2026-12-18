---
title: 'Lab 8.2 – Run the Autopilot companion'
lab:
    title: 'Lab 8.2 – Run the Autopilot companion'
    module: 'Day 2 – Migrate, customize, operate'
---

# Lab 8.2 – Run the Autopilot companion

**Estimated time:** 20 minutes

> **Draft:** This lab is new and has not been run in this environment yet. If a step behaves differently, tell the trainer.

**Goal:** Register the companion page in your tenant, find CL1 by serial number and change its group tag, assigned user and device name.

**Why:** Service desks and staging benches change Autopilot properties all day. The companion does it with the technician's own account, so Intune RBAC and the audit log apply, and nobody needs the full admin center.

1. On the lab host, open the Microsoft Entra admin center → **Entra ID** → **App registrations** → **New registration**.

    | Setting | Value |
    |---|---|
    | Name | `Autopilot companion` |
    | Supported account types | Accounts in this organizational directory only |
    | Redirect URI | **Single-page application (SPA)** – the URL of the [companion page](../../Toolbox/Companion/autopilot-companion.html) as shown on the page |

2. In the new app → **API permissions** → **Add a permission** → **Microsoft Graph** → **Delegated permissions**: add `DeviceManagementServiceConfig.ReadWrite.All` and `User.ReadBasic.All`. Select **Grant admin consent for** your tenant.
3. Copy **Application (client) ID** and **Directory (tenant) ID** from the **Overview** page.
4. Open the companion page, enter both IDs and select **Sign in**. Sign in with your tenant admin account.
5. On CL1, read the serial number with `(Get-CimInstance Win32_BIOS).SerialNumber`. In the companion, find CL1 with its first characters. CL1 is registered since Lab 3.2.
6. Select CL1 and set:

    | Setting | Value |
    |---|---|
    | Group tag | `Sales` |
    | Assigned user | User2's UPN |
    | Device name | `SAL-CL1` |

7. Select **Save**, wait a few minutes, then **Refresh**.
8. Check the result in the Intune admin center → **Devices** → **Windows** → **Enrollment** → **Devices** (Windows Autopilot).
9. Optional, if one of your registered VMs waits at the OOBE sign-in page: click into the VM and press the Windows key five times → **Pre-provision with Windows Autopilot**. The screen shows a QR code with the Autopilot ID of the device. In the companion select **Scan barcode**, hold the QR code (on screen or on a phone photo) in front of the camera and tap the chip **Autopilot QR · …** – the companion opens the device. Don't continue on the VM: pre-provisioning needs a physical TPM, turn the VM off.

### Checkpoint

- [ ] App registration with two delegated permissions and admin consent
- [ ] CL1 shows group tag `Sales` and User2 as assigned user in Intune

**Note:** The companion is a community-style tool from this course, not a Microsoft product. The new device name and user only take effect the next time the device runs OOBE – CL1 keeps its current name. Changing the group tag can move the device into another dynamic group and so to another deployment profile.

**Staging mode:** Turn it on, enter a group tag (and optionally a user), then scan one device after the other. Each scan with exactly one match saves the values right away – the bench workflow of the Power Apps based community companion, without Power Apps, flows or a client secret.

**Why delegated permissions:** The page has no secret and no server. Each call runs with your own token, so it can't do more than your Intune role allows.
