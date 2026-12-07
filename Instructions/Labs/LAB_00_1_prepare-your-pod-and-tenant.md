---
title: 'Lab 0.1 – Prepare your pod and tenant'
lab:
    title: 'Lab 0.1 – Prepare your pod and tenant'
    module: 'Day 1 – Prepare, register, deploy'
---

# Lab 0.1 – Prepare your pod and tenant

**Estimated time:** 30 minutes

> **Draft:** This lab is new and has not been run in this environment yet. If a step behaves differently, tell the trainer.

**Goal:** Sync User1 and User2 to your tenant, open MDM enrollment for them, brand the sign-in page and give CL3 and CL4 a hardware identity that no Autopilot tenant knows yet.

**Why:** Lab VMs are cloned. A cloned VM can carry a serial number that was registered in another tenant in an earlier course – OOBE then picks up that tenant's profile.

> **Important:** Do every step on your lab host, never on your own notebook: your corporate browser is often signed in to your production tenant.

1. Add your tenant's onmicrosoft.com default domain as UPN suffix on DC1 and change the UPNs of User1 and User2.
2. Install the Entra Cloud Sync provisioning agent on SRV1 and create a configuration for `smart.etc` with scope `OU=Cloud,DC=smart,DC=etc`.
3. Assign a license that includes Intune and Entra ID P1 to User1 and User2.
4. Entra admin center → Mobility (MDM and WIP) → Microsoft Intune: set the MDM user scope to **All**.
5. Entra admin center → Company branding: add a banner logo and sign-in page text (it shows in OOBE).
6. On the Hyper-V host, with CL3 and CL4 switched off, give both VMs a new BIOS serial number and BIOS GUID with `Set-HyperVBiosIdentity.ps1` from the Labfiles folder. Run it once per VM.

    ```powershell
    PowerShell.exe -ExecutionPolicy Bypass -File .\Set-HyperVBiosIdentity.ps1 -VMName CL3
    ```

7. Create a checkpoint of CL3 and CL4 in OOBE (name it `OOBE`). You will return to it several times.

### Checkpoint

- [ ] User1 and User2 are synced and licensed
- [ ] MDM user scope is All
- [ ] Company branding shows a logo and sign-in text
- [ ] CL3 and CL4 have new BIOS serial numbers (`Get-CimInstance Win32_BIOS` after start) and a checkpoint `OOBE`

**Note:** Autopilot VMs need at least 2 virtual processors and 4 GB RAM, otherwise OOBE can hang at *Preparing your device for mobile management* (Learn: Windows Autopilot known issues).
