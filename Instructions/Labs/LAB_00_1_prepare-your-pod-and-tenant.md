---
title: 'Lab 0.1 – Prepare your pod and tenant'
lab:
    title: 'Lab 0.1 – Prepare your pod and tenant'
    module: 'Day 1 – Prepare, register, deploy'
---

# Lab 0.1 – Prepare your pod and tenant

**Estimated time:** 40 minutes

> **Draft:** This lab is new and has not been run in this environment yet. If a step behaves differently, tell the trainer.

**Goal:** Sync User1 and User2 to your tenant, open MDM enrollment for them, brand the sign-in page, size CL3 to CL6 for Autopilot and give the cloned CL1 and CL2 a hardware identity that no Autopilot tenant knows yet.

**Why:** CL1 and CL2 are cloned from the course image. A clone can carry a serial number that was registered in another tenant in an earlier course – OOBE then picks up that tenant's profile, and you troubleshoot a problem that isn't yours.

> **Important:** Do every step on your lab host, never on your own notebook: your corporate browser is often signed in to your production tenant.

## Sync User1 and User2

1. On DC1, open **Active Directory Domains and Trusts** → right-click the root → Properties → add your tenant's onmicrosoft.com default domain as a new UPN suffix. The default domain is on Entra admin center → Entra ID → Overview.
2. **Active Directory Users and Computers** → `OU=Cloud`: change the UPN suffix of User1 and User2 to the new domain.
3. Entra admin center → Entra ID → Entra Connect → Get started → Manage → **Download provisioning agent** (not *Download Connect Sync*). Copy the setup to SRV1 and install it there. Sign in with your tenant admin, leave **Create gMSA** selected (not *Use custom gMSA*) and enter `SMART\Administrator`.
4. Entra admin center → Entra Connect → **Cloud sync** → New configuration → **AD to Microsoft Entra ID sync**, domain `smart.etc`. Leave **Password hash sync** enabled.
5. In the new configuration → **Scoping filters**: select **Sync selected organizational units** (not *Sync selected security groups*), enter `OU=Cloud,DC=smart,DC=etc`, select **Add**, then **Save**.
6. Overview → **Review and enable** → **Enable configuration**.

   Leave device sync off. CL1 is not hybrid joined in this course – it leaves the domain in Lab 7.1. The optional Lab 7.2 turns device sync on.

7. While you wait (users show up after a few minutes): Entra admin center → Entra ID → Users. When User1 and User2 are listed with **On-premises sync enabled** = Yes, assign them a license that includes Intune and Entra ID P1 (Microsoft 365 E3/E5 or EMS E3/E5, depending on your tenant). If no license is free, remove it from two or three demo users first – never from your admin account.
8. Open each user → Properties and check that **Usage location** is set. Without a usage location, the license assignment fails.

## Open enrollment and brand the sign-in

9. Entra admin center → Entra ID → **Mobility (MDM and WIP)** → **Microsoft Intune**:

   | Setting | Value |
   |---|---|
   | MDM user scope | All |
   | Windows Information Protection (WIP) user scope | None |

   Save.

10. Entra admin center → Entra ID → **Custom branding** → **Default sign-in** → Edit (or **Customize** if no branding exists yet):

    | Tab | Setting | Value |
    |---|---|---|
    | Sign-in form | Banner logo | any small PNG (for example a logo you create in Paint) |
    | Sign-in form | Sign-in page text | `Smart Inc. – corporate devices only. Sign in with your work account.` |

    Select **Review + save** → **Save**.

> **Why branding:** OOBE shows the banner logo and the sign-in text on the work account page – it's the first proof for a user that this device belongs to the company. The profile setting **Hide change account options** in Lab 4.1 even requires company branding.

## Prepare the VMs

11. On the lab host, download the lab files of this course and unpack them:

    ```powershell
    Invoke-WebRequest -Uri 'https://github.com/happelm/Win-AutoP/archive/refs/heads/main.zip' -OutFile "$env:TEMP\Win-AutoP.zip" -UseBasicParsing
    Expand-Archive -Path "$env:TEMP\Win-AutoP.zip" -DestinationPath 'C:\Win-AutoP' -Force
    ```

12. Open an elevated PowerShell on the lab host and list your VMs. Note the exact names of CL1 to CL6 – use them in all commands below.

    ```powershell
    Get-VM | Select-Object Name, State, ProcessorCount, @{n='MemoryGB';e={$_.MemoryStartup/1GB}}, Generation
    ```

13. CL3 to CL6 are fresh Windows 11 VMs in OOBE; CL5 and CL6 run English (US). All four get a fresh BIOS serial number with every installation of the course machine – they need no new identity. The pod VMs come with 4 virtual processors and 3 GB RAM – enough for every lab except the language pack in Lab 4.2. Turn CL5 off if it is running (**Turn off** is fine – it is in OOBE) and give it 6 GB RAM:

    ```powershell
    Set-VMMemory -VMName CL5 -StartupBytes 6GB
    Get-VM CL3, CL4, CL5, CL6 | Select-Object Name, State, ProcessorCount, @{n='MemoryGB';e={$_.MemoryStartup/1GB}}
    ```

14. CL1 and CL2 are domain-joined clones from the course image. Give them a new BIOS serial number and BIOS GUID before CL1's hash goes to Autopilot in Lab 3.2. In each VM, sign in and **Shut down** Windows (not *Turn off*). Then run the script once per VM and check that it reports `ReturnValue: 0` and a new serial number:

    ```powershell
    PowerShell.exe -ExecutionPolicy Bypass -File 'C:\Win-AutoP\Win-AutoP-main\Labfiles\Set-HyperVBiosIdentity.ps1' -VMName CL1
    PowerShell.exe -ExecutionPolicy Bypass -File 'C:\Win-AutoP\Win-AutoP-main\Labfiles\Set-HyperVBiosIdentity.ps1' -VMName CL2
    ```

    Start CL1 and CL2 again and check the serial number in an elevated PowerShell on each:

    ```powershell
    Get-CimInstance Win32_BIOS | Select-Object SerialNumber
    ```

### Checkpoint

- [ ] User1 and User2 are listed in Entra ID with **On-premises sync enabled** Yes and a license
- [ ] MDM user scope is **All**
- [ ] Custom branding shows a banner logo and the sign-in page text
- [ ] CL1 and CL2 report a new BIOS serial number
- [ ] CL5 has 6 GB RAM; CL3 to CL6 are turned off in OOBE

**Note:** Learn asks for at least 2 virtual processors and 4 GB RAM for Autopilot VMs (Windows Autopilot device guidelines) – with less, OOBE can hang during the enrollment status page. In this pod 4 vCPUs and 3 GB work for all labs (lab test 2026-12). The language pack download and install in Lab 4.2 ran for about 35 minutes with 3 GB – that's why CL5 gets 6 GB.

**Note:** The hardware hash includes the serial number, and Windows Autopilot matches a device by its hash. A new serial number and BIOS GUID make a cloned VM a device that no tenant has registered. A device that is still registered in another tenant can't be imported into yours (error 808, *ZtdDeviceAssignedToOtherTenant*) – only the other tenant, or Microsoft Support with proof of ownership, can remove that registration.

**Why no checkpoints:** Every Autopilot device in this course starts from a fresh OOBE exactly once – CL3 (Lab 4.1), CL4 (Lab 5.1), CL5 (Lab 4.2), CL6 (Lab 7.2 or Lab 10.1). A second deployment of the same device goes through an Autopilot Reset (Lab 9.1) or an Intune wipe (Lab 8.1), the way it works in production. A Hyper-V checkpoint restores a disk that the tenant has already forgotten, or still remembers: the Entra device, the Intune record and the Autopilot record no longer match.

**Note:** A wrong scoping filter produces no error – the Cloud Sync configuration shows healthy and syncs nothing. If the scope was wrong, delete the configuration and create it again. To test one user, use **Provision on demand** with the distinguished name of User1.

<!-- Sources: Learn – Windows Autopilot device guidelines (2 processors, 4 GB for VMs); Manually register devices with Windows Autopilot; Entra Cloud Sync tutorial; Add company branding. Cloud Sync steps from SCMI Lab 0.1 (tested). Error 806/808 when you import Windows Autopilot device CSV files (Learn troubleshoot; add-devices page spells it ZtdDeviceAssignedToAnotherTenant). VERIFY: Custom branding blade/tab labels. -->
