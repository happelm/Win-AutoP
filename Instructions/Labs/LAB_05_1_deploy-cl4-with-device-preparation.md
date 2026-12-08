---
title: 'Lab 5.1 – Deploy CL4 with device preparation'
lab:
    title: 'Lab 5.1 – Deploy CL4 with device preparation'
    module: 'Day 1 – Prepare, register, deploy'
---

# Lab 5.1 – Deploy CL4 with device preparation

**Estimated time:** 50 minutes

> **Draft:** This lab is new and has not been run in this environment yet. If a step behaves differently, tell the trainer.

**Goal:** Deploy CL4 with Windows Autopilot device preparation – no hash, no deployment profile, no ESP – and compare what the user sees with Lab 4.1.

**Why:** Device preparation is Microsoft's newer path: the policy is targeted at the **user**, the device lands in a group during the deployment, and the report shows each app and script in near real time. Its price: OOBE isn't customized unless the device is associated with the tenant.

## Prepare the groups

1. Entra admin center → Groups → **New group**:

   | Setting | Value |
   |---|---|
   | Group type | Security |
   | Group name | `DP-Devices` |
   | Microsoft Entra roles can be assigned to the group | No |
   | Membership type | Assigned |
   | Owners | **Intune Provisioning Client** (AppId `f1346770-5b25-470b-88bd-d5744ab7952c`) |
   | Members | none |

   In some tenants the service principal is called **Intune Autopilot ConfidentialClient** – same AppId, same principal. If neither name is found, add the service principal first (see the note at the end).

2. New group: security group `DP-Users`, membership type **Assigned**, member **User2**.

## Prepare one app and one script

3. Apps → Windows → **Company Portal** (from Lab 4.1) → Properties → Assignments → Edit → add **Required** → `DP-Devices`.
4. On the lab host, save these two lines in Notepad as `C:\Win-AutoP\DP-Marker.ps1`:

   ```powershell
   New-Item -Path "$env:ProgramData\Smart" -ItemType Directory -Force | Out-Null
   "Device preparation ran at $(Get-Date -Format s)" | Set-Content -Path "$env:ProgramData\Smart\DevicePrep.txt"
   ```

5. Intune admin center → Devices → Scripts and remediations → **Platform scripts** → Add → Windows 10 and later. Name `DP-Marker`:

   | Setting | Value |
   |---|---|
   | Script location | `C:\Win-AutoP\DP-Marker.ps1` |
   | Run this script using the logged on credentials | No |
   | Enforce script signature check | No |
   | Run script in 64 bit PowerShell Host | Yes |
   | Assignments | `DP-Devices` |

> **Why the device group:** Apps and scripts in the policy must be assigned to the policy's device group and run in system context – during the deployment no user is signed in on the desktop yet.

## Create the policy

6. Intune admin center → Devices → Device onboarding → Enrollment → Windows Autopilot device preparation → **Device preparation policies** → Create → **User Driven**. Name `DP-UserDriven`.
7. **Device group**: `DP-Devices` (not `DP-Users`).
8. **Configuration settings**:

   | Section | Setting | Value |
   |---|---|---|
   | Deployment settings | Deployment mode | User-driven |
   | Deployment settings | Deployment type | Single user |
   | Deployment settings | Join type | Microsoft Entra joined |
   | Deployment settings | User account type | Standard User |
   | Out-of-box experience settings | Minutes allowed before showing installation error | 60 |
   | Out-of-box experience settings | Custom error message | `Setup failed. Call the Smart Inc. helpdesk.` |
   | Out-of-box experience settings | Allow users to skip setup after multiple attempts | No |
   | Out-of-box experience settings | Show link to diagnostics | Yes |
   | Apps | Allowed Applications | Company Portal |
   | Scripts | Allowed Scripts | `DP-Marker` |

   Leave language, keyboard, EULA, privacy and the device name template empty: they only apply to **associated** devices (trainer demo).

9. **Assignments**: `DP-Users`. Save.

## Mark CL4 as corporate

10. Personal Windows enrollment is blocked since Lab 2.1, and device preparation counts as personal without a corporate identifier. On the lab host, read the BIOS serial number of CL4:

    ```powershell
    (Get-CimInstance -Namespace root\virtualization\v2 -ClassName Msvm_VirtualSystemSettingData -Filter "ElementName='CL4' AND VirtualSystemType='Microsoft:Hyper-V:System:Realized'").BIOSSerialNumber
    ```

11. Save a CSV file `C:\Win-AutoP\CL4-corporate.csv` with **one line, no header** – manufacturer, model and serial number, exactly as Windows reports them on a Hyper-V VM:

    ```text
    Microsoft Corporation,Virtual Machine,<serial number of CL4>
    ```

12. Intune admin center → Devices → Device onboarding → Enrollment → **Corporate device identifiers** → Add → **Upload CSV file** → identifier type **Manufacturer, model, and serial number (Windows only)** → select the file → wait for the count → **Add**. The identifier shows status **Not contacted**.

## Deploy CL4

13. Hyper-V Manager: CL4 → apply checkpoint `OOBE`, start and connect.
14. Walk through OOBE and write down every page you see, for example region, keyboard, network, license terms, *How would you like to set up this device?*, sign-in, privacy. Choose **work or school** where asked.
15. Sign in as User2. After the sign-in, device preparation shows its own progress page with a percentage. Note what it lists.
16. On the desktop, check in PowerShell:

    ```powershell
    hostname
    dsregcmd /status | Select-String 'AzureAdJoined', 'DomainJoined'
    Get-Content "$env:ProgramData\Smart\DevicePrep.txt"
    ```

17. Intune admin center → Devices → Monitor → **Windows Autopilot device preparation deployments**: open the CL4 deployment and look at each app and script with its status and duration.
18. Entra admin center → Groups → `DP-Devices` → Members: CL4 was added during the deployment. Corporate device identifiers: CL4 now shows **Enrolled**.

## Compare

19. Fill in the table with what you saw today:

    | | Lab 4.1 – classic, CL3 | Lab 5.1 – device preparation, CL4 |
    |---|---|---|
    | What registers the device | | |
    | Who is targeted – device or user | | |
    | OOBE pages the user saw | | |
    | Device name | | |
    | Where you see per-app progress | | |
    | What happens on reset | | |

### Checkpoint

- [ ] CL4 is Entra joined, User2 is the primary user
- [ ] `DP-Devices` contains CL4, but you never added it
- [ ] `DevicePrep.txt` exists and Company Portal is installed
- [ ] The deployment report lists the app and the script as succeeded
- [ ] You can name two things device preparation does better than classic Autopilot and two it can't do (yet)

**Note:** Without device association, device preparation can't hide OOBE pages or name the device – CL4 keeps its random `DESKTOP-` name. On Windows 11 Pro, OOBE also asks whether the device is for personal or work use. Device association (TPM marker in UEFI, OOBE settings) needs a physical Windows 11 device with TPM 2.0; VMs aren't supported, the trainer shows it.

**Note:** Corporate identifiers only count at enrollment time. After enrollment Intune shows the ownership the enrollment path gives anyway – for device preparation that is corporate.

**Note:** If **Intune Provisioning Client** isn't found as owner, add the service principal once per tenant – in PowerShell with `Microsoft.Graph.Applications`:

```powershell
Connect-MgGraph -Scopes 'Application.ReadWrite.All' -NoWelcome
New-MgServicePrincipal -AppId 'f1346770-5b25-470b-88bd-d5744ab7952c'
```

A 409 *already in use* error means the principal exists – search for it again.

<!-- Sources: Learn – Device preparation user-driven Entra join tutorial steps 3-7 (assigned group, owner Intune Provisioning Client f1346770-..., Intune Autopilot ConfidentialClient alias, New-MgServicePrincipal, policy settings, 15-720 minutes, OOBE settings only for associated devices, 25 apps/10 scripts, system context, user-group assignment); Identify devices as corporate-owned (CSV without header, Manufacturer/model/serial type, ownership table, enrollment status). VERIFY: report path "Windows Autopilot device preparation deployments" under Devices → Monitor; exact manufacturer/model strings Hyper-V Gen2 reports; device prep progress page wording. -->
