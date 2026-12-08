---
title: 'Lab 3.2 – Harvest hashes from ConfigMgr'
lab:
    title: 'Lab 3.2 – Harvest hashes from ConfigMgr'
    module: 'Day 1 – Prepare, register, deploy'
---

# Lab 3.2 – Harvest hashes from ConfigMgr

**Estimated time:** 30 minutes

> **Draft:** This lab is new and has not been run in this environment yet. If a step behaves differently, tell the trainer.

**Goal:** Get the hardware hash of CL1 without touching the device – from the ConfigMgr hardware inventory – and import it into Autopilot with group tag `Existing`.

**Why:** This is how an existing fleet gets into Autopilot at scale, and the bridge from SCMI: every ConfigMgr client already reports its hash. Registered devices come back through Autopilot after their next reset.

## Refresh the inventory of CL1

1. CL1 has a new serial number since Lab 0.1. Sign in to CL1, open **Configuration Manager** in Control Panel → **Actions** → **Hardware Inventory Cycle** → **Run Now**.
2. While you wait (the inventory reaches the site after a few minutes): on SCCM, ConfigMgr console → Assets and Compliance → Devices → right-click CL1 → Start → **Resource Explorer** → Hardware → **PC BIOS**. When **Serial Number** shows the new serial from Lab 0.1, the inventory has arrived. If not, close Resource Explorer and open it again after two minutes. If it still shows the old serial after ten minutes, run **Discovery Data Collection Cycle** on CL1 as well and look in Monitoring → System Status → **Conflicting Records**: the new BIOS GUID changes the hardware ID ConfigMgr uses to recognize the client, and with manual conflict resolution the site waits for you to merge the record. VERIFY: conflict behavior in the pod (Hierarchy Settings → Client Approval and Conflicting Records).

## Export the report

3. ConfigMgr console → Monitoring → Reporting → Reports → **Hardware - General** → run **Windows Autopilot Device Information**. Select your collection (for example **All Systems**) and **View Report**.

   VERIFY: The pod needs a reporting services point. If **Reporting** has no reports, use the alternative in step 6 instead.

4. In the report viewer, select the **Export** icon → **CSV (comma delimited)** and save the file as `C:\Temp\Autopilot-ConfigMgr.csv`.
5. Open the file in **Notepad** – not in Excel, Excel changes the hash and the encoding. Make it match the import format:

   | Rule | |
   |---|---|
   | First line | exactly `Device Serial Number,Windows Product ID,Hardware Hash,Group Tag` |
   | Rows | one per device, only CL1 for this lab – delete the other rows |
| Serial number | must match the new serial in Resource Explorer – an old row means an old hash |
   | Windows Product ID | may stay empty (two commas in a row) |
| Quotes, extra columns | remove both – headers are case-sensitive |
   | Group Tag | add `,Existing` at the end of the CL1 row |
   | Encoding | **Save as** → Encoding **ANSI** |
   | Size | at most 500 rows per file |

   The result looks like this (hash shortened):

   ```text
   Device Serial Number,Windows Product ID,Hardware Hash,Group Tag
   1234-5678-9012-3456-7890-1234-56,,T0HyAgEAHAAAAAoAHgZhSgAACgCSBmFK...,Existing
   ```

6. **Only if there is no reporting services point:** create the same file remotely. On SCCM, in an elevated PowerShell (as `SMART\Administrator`):

   ```powershell
   Install-Script -Name Get-WindowsAutopilotInfoCommunity -Force
   & "C:\Program Files\WindowsPowerShell\Scripts\Get-WindowsAutopilotInfoCommunity.ps1" -Name CL1 -GroupTag Existing -OutputFile C:\Temp\Autopilot-ConfigMgr.csv
   ```

   The script reads the hash over WMI. If it fails with *RPC server unavailable*, the Windows Firewall on CL1 blocks remote WMI. VERIFY: remote parameter `-Name` in the community script.

## Import into Autopilot

7. Intune admin center → Devices → Device onboarding → Enrollment → Windows Autopilot → **Devices** → **Import** → select the CSV → **Import**. Importing can take several minutes – the portal shows a notification when it's done.
8. Select **Sync**, then **Refresh** until CL1 appears. A second sync within 10 minutes returns an error – wait instead. CL1 is listed with its serial number, group tag `Existing` and profile status **Not assigned**.

> **While you wait:** Look at the table in step 5 again. In production, which rows would you keep in one file? Who in your organization owns the step "clean the CSV" – and how do you make sure nobody opens it in Excel?

### Checkpoint

- [ ] Resource Explorer shows CL1's new serial number
- [ ] CL1 is listed as a Windows Autopilot device with group tag `Existing`
- [ ] No deployment profile is assigned to CL1 – on purpose, see the note

**Note:** CL1 keeps running as it is. Registration changes nothing on a running device – Autopilot only acts in OOBE. In Lab 7.1 CL1 is reinstalled with a profile JSON from a task sequence. If a profile were assigned to CL1 by then, OOBE would use the assigned profile instead of the JSON.

**Note:** The ConfigMgr report needs hardware inventory, which every client sends by default. The hash comes from WMI class `MDM_DevDetail_Ext01`, property `DeviceHardwareData` – the same source the PowerShell script reads (Learn: MDM_DevDetail_Ext01 class).

**Why not register every client at once:** A registered device that is reset runs Autopilot. That is what you want for a migration wave – and a surprise for a device that should be reinstalled the old way. Register by wave, with a group tag per wave.

<!-- Sources: Learn – How to prepare internet-based devices for co-management, section "Gather information from Configuration Manager" (report path, Export CSV); Manually register devices with Windows Autopilot (CSV format, no quotes/extra columns, case-sensitive headers, ANSI, no Excel, 500 rows; import several minutes, sync once per 10 min); Windows Autopilot for existing devices (assigned profile wins over JSON). VERIFY: reporting services point in the pod; header of the report CSV export; -Name in Get-WindowsAutopilotInfoCommunity. -->
