---
title: 'Lab 7.2 – Deploy a hybrid joined device'
lab:
    title: 'Lab 7.2 – Deploy a hybrid joined device'
    module: 'Day 2 – Migrate, customize, operate'
---

# Lab 7.2 – Deploy a hybrid joined device

**Estimated time:** 75 minutes · *optional*

> **Draft:** This lab is new and has not been run in this environment yet. If a step behaves differently, tell the trainer.

**Goal:** Deploy CL6 user-driven with Microsoft Entra hybrid join – to see every moving part, not to recommend it.

**Why:** Microsoft recommends Microsoft Entra join for new devices, also with Autopilot. Many customers still ask for hybrid join. After this lab you can show them what it costs: a connector, an OU, a domain join profile, device sync and line of sight to a domain controller.

> **Important:** CL6 needs line of sight to DC1 during OOBE – network and DNS of `smart.etc`. In your pod every client has it, as in SCMI.

## Turn on device sync

1. Entra admin center → Entra Connect → Cloud sync → your configuration → Properties → Basics: enable **device sync** (this course left it off in Lab 0.1).
2. On DC1, open an elevated **Windows PowerShell**, download the lab files and create the service connection point with your verified domain and tenant ID (Entra admin center → Overview):

   ```powershell
   Invoke-WebRequest -Uri 'https://github.com/happelm/Win-AutoP/archive/refs/heads/main.zip' -OutFile "$env:TEMP\Win-AutoP.zip" -UseBasicParsing
   Expand-Archive -Path "$env:TEMP\Win-AutoP.zip" -DestinationPath 'C:\Win-AutoP' -Force
   PowerShell.exe -ExecutionPolicy Bypass -File 'C:\Win-AutoP\Win-AutoP-main\Labfiles\HybridJoin\ConfigureSCP.ps1' -Domain <your verified tenant domain> -TenantId <your tenant ID>
   ```

3. In the same PowerShell, create the OU `Autopilot` under `OU=Cloud`:

   ```powershell
   New-ADOrganizationalUnit -Name 'Autopilot' -Path 'OU=Cloud,DC=smart,DC=etc'
   ```

   Its distinguished name is `OU=Autopilot,OU=Cloud,DC=smart,DC=etc` – inside the Cloud Sync scope, so the new computer objects are synced.

## Install the Intune Connector for Active Directory

4. On SRV1, signed in as `SMART\Administrator`: Intune admin center → Devices → Device onboarding → Enrollment → Windows Autopilot → **Intune Connector for Active Directory** → Add → **Download the on-premises Intune Connector for Active Directory** (`ODJConnectorBootstrapper.exe`). Run it, finish setup and select **Launch Intune Connector for Active Directory**.
5. Enrollment tab → **Sign In** with your tenant admin (needs an Intune license). Note the name of the managed service account the connector creates (`msaODJ` plus five characters). Close the window.
6. Allow the MSA to create computers in the new OU. Open `C:\Program Files\Microsoft Intune\ODJConnector\ODJConnectorEnrollmentWizard\ODJConnectorEnrollmentWizard.exe.config` in Notepad (as administrator) and set:

   ```xml
   <add key="OrganizationalUnitsUsedForOfflineDomainJoin" value="OU=Autopilot,OU=Cloud,DC=smart,DC=etc" />
   ```

   Save. Start menu → Intune Connector for Active Directory → Enrollment tab → **Configure Managed Service Account** → OK.

7. Intune admin center → Intune Connector for Active Directory → Refresh: SRV1 is **Active**, version 16.1.2000.3 or later.

## Register CL6

8. Hyper-V Manager: start CL6. At the first OOBE page (region) press **Shift+F10**. In the command prompt type `notepad` and press Enter.
9. On the lab host, copy the four lines below. In the CL6 window, use the Hyper-V menu **Clipboard → Type clipboard text** to type them into Notepad. CL6 runs English (US), so the keyboard in OOBE is US – check the lines for swapped characters (`-`, `;` or quotes), then copy them from Notepad.

   ```powershell
   Set-ExecutionPolicy -Scope Process -ExecutionPolicy RemoteSigned -Force
   Install-Script -Name Get-WindowsAutopilotInfoCommunity -Force
   $env:Path += ";C:\Program Files\WindowsPowerShell\Scripts"
   Get-WindowsAutopilotInfoCommunity -Online -GroupTag Hybrid
   ```

10. In the command prompt type `powershell`, check that the prompt starts with `PS`, and paste the lines (right-click). Agree to install NuGet if asked.
11. Sign in with your tenant admin and wait for **1 device imported** – usually one to four minutes. If the sign-in times out, run the last line again.
12. Close PowerShell and Notepad and **Turn off** CL6 in Hyper-V Manager.

## Build the profiles

13. Entra admin center → Groups → New group: security, **Dynamic Device**, name `Autopilot-Hybrid`, rule:

    ```text
    (device.devicePhysicalIds -any (_ -eq "[OrderID]:Hybrid"))
    ```

14. Intune admin center → Windows Autopilot → Deployment profiles → Create profile → Windows PC. Name `Autopilot Hybrid UD`:

    | Setting | Value |
    |---|---|
    | Deployment mode | User-Driven |
    | Join to Microsoft Entra ID as | Microsoft Entra hybrid joined |
    | Skip AD connectivity check | No |
    | Microsoft Software License Terms / Privacy settings / Hide change account options | Hide |
    | User account type | Standard |
    | Language (Region) | German (Austria) |
    | Automatically configure keyboard | Yes |

    There is no name template – in hybrid join the domain join profile names the device.

    **Assignments** → Included groups → **Add groups** → `Autopilot-Hybrid`. Then **Create**.

15. Devices → Configuration → Create → **Windows 10 and later** → Templates → **Domain Join**. Name `Domain join – Autopilot`:

    | Setting | Value |
    |---|---|
    | Computer name prefix | `HYB-` |
    | Domain name | `smart.etc` |
    | Organizational unit | `OU=Autopilot,OU=Cloud,DC=smart,DC=etc` |

    **Assignments** → Included groups → **Add groups** → `Autopilot-Hybrid`. Then **Create**.

16. Devices → Configuration → Create → **Windows 10 and later** → Templates → **Custom**. Name `Skip user ESP – Hybrid`, add an OMA-URI setting:

    | Setting | Value |
    |---|---|
    | Name | `SkipUserStatusPage` |
    | OMA-URI | `./Vendor/MSFT/DMClient/Provider/MS DM Server/FirstSyncStatus/SkipUserStatusPage` |
    | Data type | Boolean |
    | Value | True |

    **Assignments** → Included groups → **Add groups** → `Autopilot-Hybrid`. Then **Create**.

17. Wait until CL6 shows profile status **Assigned** in Windows Autopilot → Devices.

## Deploy CL6

18. Start CL6 and sign in as **User2** on the work account page. The enrollment status page runs; the device phase waits for the offline domain join blob, applies it and restarts.
19. After the restart, Windows shows the domain sign-in. Sign in as `SMART\User2`.
20. Trace the blob:

    | Where | What you look for |
    |---|---|
    | SRV1 → Event Viewer → Applications and Services Logs → Microsoft → Intune → **ODJConnectorService** → Admin/Operational | the request for CL6 and the blob that was created |
    | DC1 → ADUC → `OU=Autopilot` | computer object `HYB-…` created by `msaODJ…` |
    | CL6 → `dsregcmd /status` | `DomainJoined : YES`; `AzureAdJoined` becomes YES once Cloud Sync has synced the computer and the hybrid join task ran |
    | Entra admin center → Devices | first the Autopilot object, later a second object *Microsoft Entra hybrid joined* |

21. About 10 minutes after the first sign-in the hybrid join is complete. Sign out and sign in again as `SMART\User2`: `dsregcmd /status` shows `AzureAdJoined : YES` and `AzureAdPrt : YES`, and Microsoft 365 in Edge opens without a sign-in prompt.

### Checkpoint

- [ ] SRV1 is an active Intune Connector for Active Directory
- [ ] CL6 is named `HYB-…`, domain joined and in `OU=Autopilot`
- [ ] `dsregcmd /status` on CL6 shows `AzureAdJoined : YES` and single sign-on works after a new sign-in
- [ ] You can name where the ODJ blob comes from and why the device needs line of sight to a DC

**Note:** The Intune Connector for Active Directory runs as a managed service account and by default may only create computers in the **Computers** container. Each OU must be listed in the config file and confirmed with **Configure Managed Service Account**. Connector versions older than 6.2501.2000.5 can no longer process requests.

**Why Microsoft says no:** Hybrid join adds a domain controller dependency to OOBE, a server role (connector), an OU, sync delays and a second device object. Entra join with Cloud Kerberos trust reaches on-premises file shares without any of it.

<!-- Sources: Learn – User-driven Microsoft Entra hybrid join tutorial steps 2, 7, 8 (updated connector, msaODJ, ODJConnectorEnrollmentWizard.exe.config OrganizationalUnitsUsedForOfflineDomainJoin, Configure Managed Service Account, minimum version 6.2501.2000.5, ODJConnectorService event log, Skip AD connectivity check, domain join profile); Configure device sync with Entra Cloud Sync (ConfigureSCP.ps1, copy in Labfiles/HybridJoin from MDDMI-TS Labfiles/Demos). Pod clients have network + DNS to DC1 (Michael 2026-12-08). VERIFY: exact profile label "Skip AD connectivity check"; whether ESP shows a sign-in as SMART\User2 or continues automatically after the ODJ restart. Lab 2026-12-18: connector installed as 16.1.2000.3 (Michael). User ESP off (Learn – Troubleshooting the Enrollment Status Page, SkipUserStatusPage) because the account setup phase pops up sign-in windows until Cloud Sync device sync completes the hybrid join (Michael lab 2026-12-18). -->
