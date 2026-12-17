---
title: 'Lab 10.1 – Break and fix'
lab:
    title: 'Lab 10.1 – Break and fix'
    module: 'Day 2 – Migrate, customize, operate'
---

# Lab 10.1 – Break and fix

**Estimated time:** 45 minutes

> **Draft:** This lab is new and has not been run in this environment yet. If a step behaves differently, tell the trainer.

**Goal:** In pairs, one breaks an Autopilot deployment in the other's tenant, the other finds the phase, the evidence and the fix – with the built-in tools only.

**Why:** Autopilot failures look alike from the outside ("it hangs" or "something went wrong"). The fastest fix starts with the right phase.

## Rules

1. The trainer hands each pair scenario cards. The **breaker** reads a card and changes your partner's tenant as described – the partner doesn't watch.
2. The **fixer** deploys the device that the card names once more, as in Lab 4.1, 4.2 or 5.1:

   | Device | How it goes back to OOBE |
   |---|---|
   | CL3, CL4, CL5 | Intune admin center → Devices → Windows → the device → **Wipe**. Leave **Retain enrollment state and user account** cleared. The VM restarts into OOBE after 15 to 30 minutes. |
   | CL6 (if you skipped Lab 7.2) | Fresh in OOBE – register it from OOBE with the group tag on the card first (Lab 3.1). |

   Start the wipe right after the breaker is done – it is the longest wait of the round.
3. Before opening any log, the fixer writes down the suspected phase:

   | Phase | Typical symptom |
   |---|---|
   | Registration / profile | Normal OOBE – region, keyboard, no branding |
   | Entra join | Error right after the work account sign-in |
   | MDM enrollment | *Something went wrong* with an error code, or join without enrollment |
   | ESP – device setup | Hangs or times out on *Device setup* |
   | ESP – account setup | Hangs on *Account setup* after the first sign-in |
   | Device preparation | Error on the device preparation progress page |

4. Then find the evidence, fix it, deploy again and confirm. Swap roles after each card.

## Your toolbox

| Tool | Where | Shows |
|---|---|---|
| Diagnostics page | **Ctrl+Shift+D** during the ESP (Windows 11, user-driven) or **View diagnostics** on the error page | phases, apps and policies with status and timing; log export |
| Autopilot event log | Event Viewer → Applications and Services Logs → Microsoft → Windows → **ModernDeployment-Diagnostics-Provider** → **Autopilot** | profile download and profile settings |
| MDM event log | … → Microsoft → Windows → **DeviceManagement-Enterprise-Diagnostics-Provider** → **Admin** | enrollment and policy errors |
| Provisioning log | … → Microsoft → Windows → **Provisioning-Diagnostics-Provider** → **Admin** | ESP app failures and time-outs |
| Device registration log | … → Microsoft → Windows → **User Device Registration** → **Admin** | Entra join errors |
| MDM diagnostics | `mdmdiagnosticstool.exe -area "DeviceEnrollment;DeviceProvisioning;Autopilot" -zip C:\Users\Public\Documents\MDMDiag.zip` | all of the above plus `MDMDiagReport.html` and a registry dump |
| Intune | Devices → Monitor → **Enrollment failures**, **Windows Autopilot deployments**, **Windows Autopilot device preparation deployments** | the service side of the same deployment |
| Windows Autopilot → Devices | profile status, group tag, associated devices | whether the device ever got a profile |

During OOBE, open the logs with **Shift+F10** → `eventvwr.msc` or `powershell`.

## Record your result

5. For each card, fill in one row:

   | Card | Suspected phase | Evidence (log + entry, or portal + value) | Fix | Time to fix |
   |---|---|---|---|---|
   | | | | | |
   | | | | | |

### Checkpoint

- [ ] Two cards solved per person
- [ ] For each card: phase, evidence, fix
- [ ] Your partner's tenant is back to the state after Lab 9.1 – every change of the cards is undone

**Note:** The diagnostics page needs **Show app and profile configuration progress** and **Turn on log collection and diagnostics page for end users** set to Yes in the ESP – both are set in `ESP-Finance`.

**Note:** On a failure, Autopilot collects diagnostics automatically and uploads them to Intune: Devices → the device → **Device diagnostics**.

<!-- Sources: Learn – Windows Autopilot troubleshooting FAQ (diagnostics page conditions, Ctrl+Shift+D, ModernDeployment-Diagnostics-Provider/Autopilot, automatic diagnostics collection); Collect MDM logs (mdmdiagnosticstool -area -zip, MDMDiagReport.html, RegistryDump); Troubleshooting Entra device registration and Autopilot (evtx list incl. provisioning-diagnostics-provider-admin). Scenario cards: trainer material, not in this repo. VERIFY: report names under Devices → Monitor. -->
