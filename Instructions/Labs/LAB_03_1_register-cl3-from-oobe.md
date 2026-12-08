---
title: 'Lab 3.1 – Register CL3 from OOBE'
lab:
    title: 'Lab 3.1 – Register CL3 from OOBE'
    module: 'Day 1 – Prepare, register, deploy'
---

# Lab 3.1 – Register CL3 from OOBE

**Estimated time:** 30 minutes

> **Draft:** This lab is new and has not been run in this environment yet. If a step behaves differently, tell the trainer.

**Goal:** Upload the hardware hash of CL3 straight from OOBE, with group tag `Finance`, and build a dynamic device group that catches every Finance device.

**Why:** The group tag is the handle that sorts registered devices into groups – and so into deployment profiles. The OEM or reseller can set it on import, you can change it later.

## Upload the hardware hash

1. Hyper-V Manager: start CL3. At the first OOBE page (region) press **Shift+F10**. In the command prompt type `notepad` and press Enter.
2. On the lab host, copy the four lines below. In the CL3 window, use the Hyper-V menu **Clipboard → Type clipboard text** to type them into Notepad. Check them for wrong characters (the keyboard layout of OOBE can swap `-`, `;` or quotes), then copy them from Notepad.

   ```powershell
   Set-ExecutionPolicy -Scope Process -ExecutionPolicy RemoteSigned -Force
   Install-Script -Name Get-WindowsAutopilotInfoCommunity -Force
   $env:Path += ";C:\Program Files\WindowsPowerShell\Scripts"
   Get-WindowsAutopilotInfoCommunity -Online -GroupTag Finance
   ```

3. In the command prompt type `powershell`, check that the prompt starts with `PS`, and paste the lines (right-click). Agree to install NuGet if asked.
4. Sign in with your tenant admin. On first use, accept the permission request for Microsoft Graph PowerShell (**Consent on behalf of your organization**). Wait for **1 device imported** – usually one to four minutes. If the sign-in times out, run the last line again.

   > **While you wait:** Read the output. The script reads the hash from WMI (`MDM_DevDetail_Ext01`, property `DeviceHardwareData`) and the serial number from `Win32_BIOS`, then imports both with the group tag through Microsoft Graph.

5. Close PowerShell and Notepad and **Turn off** CL3 in Hyper-V Manager. Don't let it continue OOBE: CL3 downloads its Autopilot profile when OOBE starts, and no profile is assigned yet – that is Lab 4.1.

## Find the device and catch it with a group

6. Intune admin center → Devices → Device onboarding → Enrollment → Windows Autopilot → **Devices**. Refresh until CL3 shows up. Check:

   | Column | Expected |
   |---|---|
   | Serial number | the serial number of CL3 |
   | Manufacturer / Model | Microsoft Corporation / Virtual Machine |
   | Group tag | `Finance` |
   | Profile status | Not assigned |

7. Entra admin center → Entra ID → Devices → All devices: search for the serial number. Registration already created a device object with the serial number as name – join type Microsoft Entra joined, but no MDM and no owner yet. Open it and note the **Object ID**.
8. Entra admin center → Groups → **New group**:

   | Setting | Value |
   |---|---|
   | Group type | Security |
   | Group name | `Autopilot-Finance` |
   | Membership type | Dynamic Device |
   | Dynamic query | see below |

   Add dynamic query → **Edit** the rule syntax and paste:

   ```text
   (device.devicePhysicalIds -any (_ -eq "[OrderID]:Finance"))
   ```

   Save and **Create**.

9. While dynamic membership is processed (a few minutes), look at what the rule matches. The portal doesn't show the physical IDs of a device – Graph Explorer does. Sign in as your tenant admin. Method **GET** – clear the URL box first, then paste and replace `<object id>`:

   ```text
   https://graph.microsoft.com/v1.0/devices/<object id>?$select=displayName,physicalIds
   ```

   Find the entries `[ZTDID]:…` (the device is registered for Autopilot) and `[OrderID]:Finance` (the group tag). Consent to `Device.Read.All` if Graph Explorer asks.

10. Open `Autopilot-Finance` → Members: CL3 (serial number as name) is listed.

### Checkpoint

- [ ] CL3 is listed as a Windows Autopilot device with group tag `Finance`
- [ ] The Entra device object of CL3 carries `[ZTDID]` and `[OrderID]:Finance` in `physicalIds`
- [ ] `Autopilot-Finance` contains the CL3 device object
- [ ] CL3 is turned off and still in OOBE

**Note:** Microsoft recommends the hash upload through Intune only for testing and limited scenarios. Production devices come registered from the OEM, reseller or distributor (Learn: Manually register devices with Windows Autopilot).

**Note:** `Get-WindowsAutopilotInfoCommunity` is a community fork of Microsoft's `Get-WindowsAutopilotInfo` script, both in the PowerShell Gallery. To upload a hash you need **Intune Administrator** or **Policy and Profile Manager**, plus consent for Microsoft Graph PowerShell.

**Note:** Three more ways to get a hash without a script: the **Diagnostics page** in OOBE on Windows 11 (**Ctrl+Shift+D** → export the logs, the CSV is inside), on the desktop **Settings → Accounts → Access work or school → Export your management log files** (CSV in `C:\Users\Public\Documents\MDMDiagnostics`), and ConfigMgr (Lab 3.2).

**Why a dynamic group on the group tag:** The rule catches every device that will ever be imported with tag `Finance` – no manual group membership per device. `[ZTDId]` instead of `[OrderID]` catches all Autopilot devices; `[PurchaseOrderId]` catches the purchase order number from the OEM.

<!-- Sources: Learn – Manually register devices with Windows Autopilot (roles, Graph PowerShell consent, Diagnostics page, desktop hash export, MDMDiagnostics path); Create device groups for Windows Autopilot (ZTDid, OrderID, PurchaseOrderId rules); MDDMI Lab 3.4 (tested) for the Shift+F10 / Type clipboard text pattern. VERIFY: physicalIds casing ([ZTDID] vs [ZTDId]) in Graph output; Graph Explorer consent scope. -->
