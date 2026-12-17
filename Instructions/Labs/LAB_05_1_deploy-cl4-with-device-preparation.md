---
title: 'Lab 5.1 – Deploy CL4 with device preparation'
lab:
    title: 'Lab 5.1 – Deploy CL4 with device preparation'
    module: 'Day 1 – Prepare, register, deploy'
---

# Lab 5.1 – Deploy CL4 with device preparation

**Estimated time:** 55 minutes

> **Draft:** This lab is new and has not been run in this environment yet. If a step behaves differently, tell the trainer.

**Goal:** Deploy CL4 with Windows Autopilot device preparation – no hash, no deployment profile, no ESP – let the Company Portal show the remaining setup on the desktop, and compare what the user sees with Lab 4.1.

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

## Prepare the apps and one script

3. Apps → Windows → **Company Portal** (from Lab 4.1, install behavior **System**) → Properties → Assignments → Edit → add **Required** → `DP-Devices`.
4. Apps → Windows → **Create** → **Microsoft Store app (new)** → search `Microsoft To Do` → select it:

   | Setting | Value |
   |---|---|
   | Install behavior | System |
   | Assignment | Required → `DP-Devices` |

   To Do is **not** added to the policy below: it installs after the desktop, and the Company Portal shows its progress.
5. On the lab host, save these lines in Notepad as `C:\Win-AutoP\DP-OobeSettings.ps1` – it writes a marker and turns off the EEA single sign-on prompt (`AutoAcceptSsoPermission`) before the user reaches the desktop:

   ```powershell
   New-Item -Path "$env:ProgramData\Smart" -ItemType Directory -Force | Out-Null
   "Device preparation ran at $(Get-Date -Format s)" | Set-Content -Path "$env:ProgramData\Smart\DevicePrep.txt"
   foreach ($key in 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\AAD', 'HKLM:\SOFTWARE\Policies\Microsoft\AAD') {
       New-Item -Path $key -Force | Out-Null
       New-ItemProperty -Path $key -Name AutoAcceptSsoPermission -PropertyType DWord -Value 1 -Force | Out-Null
   }
   ```

6. Intune admin center → Devices → Scripts and remediations → **Platform scripts** → Add → Windows 10 and later. Name `DP-OobeSettings`:

   | Setting | Value |
   |---|---|
   | Script location | `C:\Win-AutoP\DP-OobeSettings.ps1` |
   | Run this script using the logged on credentials | No |
   | Enforce script signature check | No |
   | Run script in 64 bit PowerShell Host | Yes |
   | Assignments | `DP-Devices` |

> **Why the device group:** Apps and scripts in the policy must be assigned to the policy's device group and run in system context – during the deployment no user is signed in on the desktop yet.

## Create the policy

7. Intune admin center → Devices → Device onboarding → Enrollment → Windows Autopilot device preparation → **Device preparation policies** → Create → **User Driven**. Name `DP-UserDriven`.
8. **Device group**: `DP-Devices` (not `DP-Users`).
9. **Configuration settings**:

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
   | Scripts | Allowed Scripts | `DP-OobeSettings` |
   | Desktop onboarding settings | Automatically launch the Company Portal app and display status for remaining configuration | Yes |

   Leave language, keyboard, EULA, privacy and the device name template empty: they only apply to **associated** devices (trainer demo).

10. **Assignments**: `DP-Users`. Save.

## Mark CL4 as corporate

11. Personal Windows enrollment is blocked since Lab 2.1, and device preparation counts as personal without a corporate identifier. On the lab host, read the BIOS serial number of CL4:

    ```powershell
    (Get-CimInstance -Namespace root\virtualization\v2 -ClassName Msvm_VirtualSystemSettingData -Filter "ElementName='CL4' AND VirtualSystemType='Microsoft:Hyper-V:System:Realized'").BIOSSerialNumber
    ```

12. Save a CSV file `C:\Win-AutoP\CL4-corporate.csv` with **one line, no header** – manufacturer, model and serial number, exactly as Windows reports them on a Hyper-V VM:

    ```text
    Microsoft Corporation,Virtual Machine,<serial number of CL4>
    ```

13. Intune admin center → Devices → Device onboarding → Enrollment → **Corporate device identifiers** → Add → **Upload CSV file** → identifier type **Manufacturer, model, and serial number (Windows only)** → select the file → wait for the count → **Add**. The identifier shows status **Not contacted**.

## Deploy CL4

14. Hyper-V Manager: start CL4 (still off in OOBE) and connect.
15. Walk through OOBE and write down every page you see, for example region, keyboard, network, license terms, *Let's name your device*, *How would you like to set up this device?*, sign-in, privacy. Name the device `CL4` and choose **work or school** where asked.
16. Sign in as User2. After the sign-in, device preparation shows its own progress page with a percentage. Note what it lists.
17. On the desktop, the **Company Portal** opens by itself with the **Desktop onboarding** page: required apps with their status (Microsoft To Do installs now) and the compliance state. Keep working – the page doesn't block you. Wait for **You're all set!**
18. In PowerShell:

    ```powershell
    hostname
    dsregcmd /status | Select-String 'AzureAdJoined', 'DomainJoined'
    Get-Content "$env:ProgramData\Smart\DevicePrep.txt"
    ```

19. Intune admin center → Devices → Monitor → **Windows Autopilot device preparation deployments**: open the CL4 deployment and look at each app and script with its status and duration. Under **Device** → **Status details** you see whether the Desktop onboarding page was shown.
20. Entra admin center → Groups → `DP-Devices` → Members: CL4 was added during the deployment. Corporate device identifiers: CL4 now shows **Enrolled**.

## Compare

21. Fill in the table with what you saw today:

    | | Lab 4.1 – classic, CL3 | Lab 5.1 – device preparation, CL4 |
    |---|---|---|
    | What registers the device | | |
    | Who is targeted – device or user | | |
    | OOBE pages the user saw | | |
    | Device name | | |
    | Where you see per-app progress | | |
    | What the user sees after the desktop appears | | |
    | What happens on reset | | |

### Checkpoint

- [ ] CL4 is Entra joined, User2 is the primary user
- [ ] `DP-Devices` contains CL4, but you never added it
- [ ] `DevicePrep.txt` exists and Company Portal is installed
- [ ] The Company Portal opened by itself and showed **You're all set!** after To Do was installed
- [ ] The deployment report lists the app and the script as succeeded
- [ ] You can name two things device preparation does better than classic Autopilot and two it can't do (yet)

**Note:** The *personal or work* page, the naming page and the other OOBE pages only go away with device association – physical Windows 11 devices with TPM 2.0 only, trainer demo.

**Note:** If **Intune Provisioning Client** isn't found as owner, add the service principal once per tenant – in PowerShell with `Microsoft.Graph.Applications`:

```powershell
Connect-MgGraph -Scopes 'Application.ReadWrite.All' -NoWelcome
New-MgServicePrincipal -AppId 'f1346770-5b25-470b-88bd-d5744ab7952c'
```

A 409 *already in use* error means the principal exists – search for it again.

<!-- Sources: Learn – Admin control for SSO prompts in Windows (HKLM\SOFTWARE\Policies\Microsoft\Windows\AAD AutoAcceptSsoPermission DWORD 1, needs KB5101650 July 2026 on 24H2/25H2; the screenshot on that page shows Policies\Microsoft\AAD without \Windows – script writes both; VERIFY which one works). Learn – Configure the desktop onboarding experience in Company Portal (CP 11.2.2099.0+, System, Required to device group + Allowed Applications, setting name, You're all set!, Status details in report, Available/LOB apps not tracked, auto-launch only after first sign-in); Device association overview (Pro page hidden only for associated devices) + requirements (physical only, KB5120998); Intune Customer Success blog "Introducing desktop onboarding for Windows Autopilot device preparation". Learn – Device preparation user-driven Entra join tutorial steps 3-7 (assigned group, owner Intune Provisioning Client f1346770-..., Intune Autopilot ConfidentialClient alias, New-MgServicePrincipal, policy settings, 15-720 minutes, OOBE settings only for associated devices, 25 apps/10 scripts, system context, user-group assignment); Identify devices as corporate-owned (CSV without header, Manufacturer/model/serial type, ownership table, enrollment status). VERIFY: To Do as Store app name; desktop onboarding with no compliance policy assigned (default Compliant); report path "Windows Autopilot device preparation deployments" under Devices → Monitor; exact manufacturer/model strings Hyper-V Gen2 reports; device prep progress page wording. -->
