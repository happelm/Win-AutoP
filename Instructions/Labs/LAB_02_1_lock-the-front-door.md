---
title: 'Lab 2.1 – Lock the front door'
lab:
    title: 'Lab 2.1 – Lock the front door'
    module: 'Day 1 – Prepare, register, deploy'
---

# Lab 2.1 – Lock the front door

**Estimated time:** 20 minutes

> **Draft:** This lab is new and has not been run in this environment yet. If a step behaves differently, tell the trainer.

**Goal:** Make sure only devices your organization knows can enroll: block personally owned Windows devices, check who may join devices to Entra ID, and predict which enrollment paths stay open.

**Why:** Autopilot registration marks a device as corporate. Blocking personal enrollment turns that into a real gate – and it's the reason why device preparation in Lab 5.1 needs corporate identifiers.

## Block personally owned Windows devices

1. Intune admin center → Devices → Device onboarding → **Enrollment** → Enrollment options → **Device platform restriction** → **Windows restrictions**. Open the default restriction **All Users** → Properties → Platform settings → **Edit**:

   | Type | Platform | Personally owned devices |
   |---|---|---|
   | Windows (MDM) | Allow | **Block** |

   Leave the OS version fields empty. Review + save.

2. Same page → **Device limit restriction** → **All Users**: note the limit. User1 and User2 enroll only a few devices in this course, the default is enough.

## Check who may join devices

3. Entra admin center → Entra ID → Devices → **Device settings**. Check and note:

   | Setting | Expected value | Why it matters |
   |---|---|---|
   | Users may join devices to Microsoft Entra | All | User-driven Autopilot and device preparation join the device as the signed-in user |
   | Maximum number of devices per user | 50 (default) | The Entra limit counts joined and registered devices |
   | Require multifactor authentication (MFA) to register or join devices | No | Microsoft recommends a Conditional Access policy with the user action *Register or join devices* instead |

   Change nothing if the values match. Selected users would also work, as long as User1 and User2 are included.

## Predict the open paths

4. Copy the table into a text file and fill in the last column **before** you look at the answer. Use only what you set in step 1.

   | Enrollment path | Blocked by the restriction? |
   |---|---|
   | Classic Autopilot, device registered (Lab 4.1) | |
   | Entra join in OOBE without Autopilot | |
   | Autopilot device preparation without corporate identifier (Lab 5.1) | |
   | Autopilot for existing devices – profile JSON from a task sequence (Lab 7.1) | |
   | Settings → Access work or school → Add work account | |
   | Co-management auto-enrollment from ConfigMgr | |

<details markdown="1">
<summary>Answer</summary>

| Enrollment path | Blocked by the restriction? |
|---|---|
| Classic Autopilot, device registered | No – Autopilot is always corporate |
| Entra join in OOBE without Autopilot | Yes, unless a corporate identifier matches |
| Autopilot device preparation without corporate identifier | Yes – add a corporate identifier or use device association |
| Autopilot for existing devices – profile JSON | Yes, unless a corporate identifier matches |
| Settings → Access work or school → Add work account | Yes, unless a corporate identifier matches |
| Co-management auto-enrollment from ConfigMgr | No – always corporate |

Source: Learn – Identify devices as corporate-owned, table *Windows enrollment types*.

</details>

### Checkpoint

- [ ] The default Windows restriction blocks personally owned Windows (MDM) devices
- [ ] Users may join devices to Microsoft Entra: All (or a group with User1 and User2)
- [ ] You can name the three ways to get past the block: Autopilot registration, corporate identifiers, device association

**Note:** A Windows corporate identifier is a CSV line with manufacturer, model and serial number – no header, no device details. It only counts at enrollment time. After the enrollment, Intune shows the ownership the enrollment path would give anyway.

**Note:** Blocked enrollments show up in Intune admin center → Devices → Monitor → **Enrollment failures** with the reason *Enrollment restriction not met*.

<!-- Sources: Learn – Identify devices as corporate-owned (ownership table, CSV format, enrollment failures), Create device platform restrictions, Device prep tutorial step 2 (allow users to join). Path from Learn device platform restriction. VERIFY: exact Entra device settings labels (MFA setting wording), device limit default page name. -->
