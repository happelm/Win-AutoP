---
title: 'Lab 10.2 – Leave no trace'
lab:
    title: 'Lab 10.2 – Leave no trace'
    module: 'Day 2 – Migrate, customize, operate'
---

# Lab 10.2 – Leave no trace

**Estimated time:** 20 minutes

> **Draft:** This lab is new and has not been run in this environment yet. If a step behaves differently, tell the trainer.

**Goal:** Deregister your devices from Windows Autopilot in the order Microsoft documents and remove the corporate identifiers, so no hardware of this pod stays tied to your tenant.

**Why:** A registration outlives the device record in Intune. A device that stays registered runs into your OOBE after its next reset – wherever it is by then. In production this is the last step before a device is sold, returned or sent to repair.

## Deregister in the right order

1. Intune admin center → Devices → Windows → Windows devices: select every device of this course (`FIN-…`, `AT-…`, `EXS-…`, CL4, `HYB-…` and old records from wipes in Lab 10.1) → **Delete**. Answer **Yes** – a delete only removes the record, the VMs are thrown away anyway.
2. Windows Autopilot → **Devices**: for each of CL1, CL3, CL5 and – if you registered it – CL6, select the device → **…** → **Unassign user** if the option is offered. Then select all of them → **Delete** → Yes.
3. Select **Sync**, then **Refresh** every few minutes until the list is empty.
4. Entra admin center → Entra ID → Devices → All devices: look, don't delete. Microsoft advises against deleting Entra joined device objects by hand after a deregistration – a device that was enrolled can stay listed. Hybrid joined objects (`HYB-…`) leave Entra ID once you delete the computer in AD (*Remove the rest*) and Cloud Sync runs.

## Remove the rest

5. Devices → Device onboarding → Enrollment → **Corporate device identifiers**: select CL1 and CL4 → **Delete**.
6. If you did Lab 7.2: DC1 → ADUC → `OU=Autopilot` → delete the `HYB-…` computer. Intune admin center → Intune Connector for Active Directory: SRV1 stays listed and is cleaned up automatically after 30 days of inactivity.
7. ConfigMgr console → Assets and Compliance → Devices: delete CL1's old client record. DC1 → ADUC → `OU=Cloud`: delete CL1's old computer object – CL1 left the domain in Lab 7.1.
8. Optional, if your tenant is used again: delete the companion app registration from Lab 8.2 (Entra admin center → App registrations).

### Checkpoint

- [ ] Windows Autopilot → Devices is empty after a sync
- [ ] No corporate device identifiers left
- [ ] No device records of this course left in Intune, AD or ConfigMgr

**Note:** The order matters: Intune record first, then the Autopilot registration. Out of order, you can end up with orphaned records or a device that can't be registered again. Since 2307 you can delete a registration without deleting the Intune record (one-step removal) – the device then stays managed, it just won't run Autopilot after a reset.

**Note:** If a device you own is still registered in a tenant you no longer have access to, only Microsoft Support can remove it – with proof of ownership (invoice with serial number and your company's name).

<!-- Sources: Learn – Windows Autopilot registration overview, section Deregister a device (Intune first, unassign user, delete, sync; don't delete Entra joined objects by hand; hybrid: delete AD object); What's new 2307 one-step removal; Error 806 or 808 when you import Windows Autopilot device CSV files (support with proof of ownership); Identify devices as corporate-owned (delete identifiers doesn't change ownership); Windows Autopilot known issues (inactive connectors cleaned up after 30 days). -->
