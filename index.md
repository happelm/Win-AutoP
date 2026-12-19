---
title: Windows Autopilot Lab Instructions
permalink: index.html
---

# Windows Autopilot workshop

Lab instructions for the two-day Windows Autopilot workshop. It follows SCMI as the next step, but stands on its own.

### Day 1 – Prepare, register, deploy

By the end of Day 1 your users are synced, CL3 is a registered Autopilot device deployed user-driven, CL5 has been localized to German (Austria) during the ESP, CL1's hash comes from ConfigMgr, and CL4 is deployed with Autopilot device preparation.

| Lab | Title | Time |
|---|---|---|
| 0.1 | [Prepare your pod and tenant](Instructions/Labs/LAB_00_1_prepare-your-pod-and-tenant.html) | 40 min |
| 2.1 | [Lock the front door](Instructions/Labs/LAB_02_1_lock-the-front-door.html) | 20 min |
| 3.1 | [Register CL3 from OOBE](Instructions/Labs/LAB_03_1_register-cl3-from-oobe.html) | 30 min |
| 3.2 | [Harvest hashes from ConfigMgr](Instructions/Labs/LAB_03_2_harvest-hashes-from-configmgr.html) | 30 min |
| 4.1 | [Deploy CL3 user-driven](Instructions/Labs/LAB_04_1_deploy-cl3-user-driven.html) | 60 min |
| 4.2 | [Deploy CL5 for Austria](Instructions/Labs/LAB_04_2_deploy-cl5-for-austria.html) | 50 min |
| 5.1 | [Deploy CL4 with device preparation](Instructions/Labs/LAB_05_1_deploy-cl4-with-device-preparation.html) | 45 min |

### Day 2 – Migrate, customize, operate

By the end of Day 2 CL1 has left ConfigMgr as an Entra joined Autopilot device, CL5 carries a branded first desktop, CL3 has been repurposed for a new user, CL5 has been rebuilt from the cloud – and you have read the logs of a broken deployment.

| Lab | Title | Time |
|---|---|---|
| 6.0 | [Prepare the image and CL3](Instructions/Labs/LAB_06_0_prepare-the-image-and-cl3.html) | 20 min |
| 7.1 | [Move CL1 with Autopilot for existing devices](Instructions/Labs/LAB_07_1_move-cl1-with-autopilot-for-existing-devices.html) | 75 min |
| 7.2 | [Deploy a hybrid joined device](Instructions/Labs/LAB_07_2_deploy-a-hybrid-joined-device.html) | 75 min (optional) |
| 8.1 | [Brand the OOBE](Instructions/Labs/LAB_08_1_brand-the-oobe.html) | 45 min |
| 8.2 | [Run the Autopilot companion](Instructions/Labs/LAB_08_2_run-the-autopilot-companion.html) | 20 min |
| 9.1 | [Climb the recovery ladder](Instructions/Labs/LAB_09_1_climb-the-recovery-ladder.html) | 90 min |
| 10.1 | [Read the logs on a broken device](Instructions/Labs/LAB_10_1_read-the-logs-on-a-broken-device.html) | 45 min |

### Trainer demos

Pre-provisioning, self-deploying mode and device association need a physical device with TPM 2.0 – virtual machines aren't supported. The trainer shows them.

| Demo | |
|---|---|
| [Pre-provisioning](Instructions/Demos/pre-provisioning.html) | technician flow, QR code with the companion, reseal, user flow |
| [Self-deploying mode](Instructions/Demos/self-deploying-mode.html) | userless kiosk or shared device |
| [Device association](Instructions/Demos/device-association.html) | device preparation with a TPM-backed tenant marker |

### Tools

| Tool | |
|---|---|
| [Autopilot companion](Toolbox/Companion/autopilot-companion.html) | find Autopilot devices by barcode, set group tag, user and name, pre-associate from the OOBE QR code, open on a phone |

### Day notes

Summary of each day with sources – the slide content in reading form.

| Day | Notes |
|---|---|
| 1 | [Prepare, register, deploy](Instructions/Notes/DAY_01_notes.html) |
| 2 | [Migrate, customize, operate](Instructions/Notes/DAY_02_notes.html) |

### Appendix

[Links and sources](Instructions/Appendix.html)

## About this guide

Each lab lists its goal, the steps at task level (not every click) and a checkpoint you confirm before moving on. Menu paths use → between levels. Labs build on each other – work through them in order.

### Your lab pod

One isolated pod and one Microsoft 365 E3 or E5 tenant per participant – nothing is shared.

| System | Role | State at the start |
|---|---|---|
| DC1 | AD DS and DNS, domain smart.etc | `OU=Cloud` holds User1, User2, CL1, CL2 |
| SCCM | Primary site, ConfigMgr | CL1 is a client |
| SRV1 | Windows Server, domain joined | Cloud Sync agent (Lab 0.1), Intune Connector for AD (Lab 7.2) |
| CL1 | Windows 11, domain joined, ConfigMgr client | Not hybrid joined, not in Intune – moved to Autopilot on Day 2 |
| CL3 / CL4 | Windows 11, no domain | In OOBE – your Autopilot devices |
| CL5 / CL6 | Windows 11 English (US), no domain | In OOBE – CL5 for the Austria deployment (Lab 4.2), CL6 for the hybrid join (Lab 7.2) |
| Tenant | Microsoft 365 E3 or E5 | Your tenant admin account from your lab hoster |

### Accounts

| Account | Where | Used for |
|---|---|---|
| SMART\Administrator | DC1, SCCM, SRV1 | Domain and ConfigMgr administration |
| User1 | Synced from `OU=Cloud` | CL3, CL1 |
| User2 | Synced from `OU=Cloud` | CL4, CL5, CL6 |
| Tenant admin | Your tenant | Entra admin center, Intune admin center |

Passwords are on the pod card from the trainer.
