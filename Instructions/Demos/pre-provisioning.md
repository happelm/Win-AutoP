---
title: 'Demo – Pre-provisioning'
---

# Demo – Pre-provisioning

**Estimated time:** 30 minutes (technician flow) + 15 minutes (user flow)

**Goal:** Show the technician flow (Windows key five times in OOBE), the QR code with the Autopilot ID, the device ESP, **Reseal**, and the user flow on the physical demo device.

**Why physical:** Pre-provisioning uses self-deploying capabilities – TPM 2.0 with device attestation. Virtual machines aren't supported, including Hyper-V vTPM.

## Prepare (before the course day)

1. Physical device with TPM 2.0, Windows 11 Pro, Enterprise or Education, wired network (Wi-Fi needs region, language and keyboard first). Register it for Autopilot with group tag `PreProv`.
2. Entra admin center → Groups → New group: security, **Dynamic Device**, name `Autopilot-PreProv`, rule:

   ```text
   (device.devicePhysicalIds -any (_ -eq "[OrderID]:PreProv"))
   ```

3. Intune admin center → Windows Autopilot → Deployment profiles → Create profile → Windows PC. Name `Autopilot PreProv UD`:

   | Setting | Value |
   |---|---|
   | Deployment mode | User-Driven |
   | Join to Microsoft Entra ID as | Microsoft Entra joined |
   | Microsoft Software License Terms | Hide |
   | Privacy settings | Hide |
   | Hide change account options | Hide |
   | User account type | Standard |
   | Allow pre-provisioned deployment | **Yes** |
   | Language (Region) | Operating system default |
   | Automatically configure keyboard | Yes |
   | Apply device name template | Yes – {% raw %}`PRE-%RAND:5%`{% endraw %} |

   **Assignments** → Included groups → `Autopilot-PreProv`. Then **Create**.

4. Devices → Enrollment → **Enrollment Status Page** → Create. Name `ESP-PreProv`:

   | Setting | Value |
   |---|---|
   | Show app and profile configuration progress | Yes |
   | Show an error when installation takes longer than specified number of minutes | 60 |
   | Block device use until all apps and profiles are installed | Yes |
   | Block device use until required apps are installed if they are assigned to the user/device | Selected → `Autopilot Branding` (Lab 8.1) |
   | Only fail selected blocking apps in technician phase | Yes |

   **Assignments** → Included groups → `Autopilot-PreProv`. Then **Create**.

5. Assign `Autopilot Branding` and one more device-context Win32 app **Required** to `Autopilot-PreProv`, so the technician phase has something to install.
6. Wait until the device shows profile status **Assigned** in Windows Autopilot → Devices.

## Technician flow

7. Boot the device into OOBE. At the first page, don't select anything – press the **Windows** key five times → **Pre-provision with Windows Autopilot** → **Next**.
8. The screen shows organization, profile, assigned user and a **QR code** with the Autopilot ID of the device. Open the [Autopilot companion](../../Toolbox/Companion/autopilot-companion.html) on the presenter PC → **Scan barcode** → hold the QR code (or a phone photo of it) in front of the camera → tap the chip **Autopilot QR · …**. The companion opens the device.
9. In the companion, assign a user (`User2`) and save. On the device select **Refresh** – the assigned user appears. That's the bench workflow: scan, assign, refresh, provision.
10. Select **Next**. The device ESP runs **Device preparation** and **Device setup** only – the account setup phase waits for the user. Expand **Apps**: the blocking app installs now.
11. The success screen shows the elapsed time. Select **Reseal** – the device shuts down, ready to ship.

> **Without the physical device:** The QR part works on any registered VM in OOBE. Guacamole doesn't pass the Windows key: click a country in the list first, then send the key from the lab host (Windows PowerShell, VM name adjusted), then stop – the technician flow itself fails on a VM:
>
> ```powershell
> $vm = Get-CimInstance -Namespace root\virtualization\v2 -ClassName Msvm_ComputerSystem -Filter "ElementName='CL5'"
> $kb = Get-CimAssociatedInstance -InputObject $vm -ResultClassName Msvm_Keyboard
> 1..5 | ForEach-Object { Invoke-CimMethod -InputObject $kb -MethodName TypeKey -Arguments @{ keyCode = 91 } | Out-Null; Start-Sleep -Milliseconds 300 }
> ```

## User flow

12. Microsoft recommends to wait at least 90 minutes after the technician flow before the user flow (token refresh). In the course: start the user flow after the next module.
13. Turn the device on. OOBE shows the organization name; User2 signs in. Only the **Account setup** phase runs – user policies and user-targeted apps – then the desktop with the name `PRE-xxxxx`.
14. Show the device in Intune: enrollment date = technician flow, primary user = User2.

## Reset for the next demo

15. A pre-provisioned device can't re-enroll through Autopilot automatically. Intune admin center → Devices → All devices → the device → **Delete**, then reset or reinstall Windows. For self-deploying mode, change the group tag to `Kiosk`.

<!-- Sources: Learn – Windows Autopilot for pre-provisioned deployment (requirements: physical TPM 2.0 + attestation, no VMs, ESP must target the device, wired/Wi-Fi note, delete device record before re-run; technician flow Windows key x5, QR code "unique identifier for the device", Refresh, Reseal, success screen; user flow wait 90 min); Pre-provision Entra join tutorial (profile settings incl. Allow pre-provisioned deployment, technician flow ESP phases, QR on success screen Windows 10 only); Configure Windows Autopilot profiles (Allow pre-provisioned deployment No -> 0x80180005); Set up the Enrollment Status Page (Only fail selected blocking apps in technician phase). QR content = JSON with ZtdId (community: mikemdm Autopilot Companion flow Get-Autopilot-Devices-WhiteGlove; ZtdId = windowsAutopilotDeviceIdentity id, verified in tenant 2026-12-18). Hyper-V Msvm_Keyboard TypeKey keyCode 91 tested by Michael on a pod VM 2026-12-18 (QR screen appears, companion accepts the code); 2026-12-19: keys only reach OOBE after a click into the country list (focus), ReturnValue 0 otherwise too. VERIFY: exact ESP setting labels in the current portal. -->
