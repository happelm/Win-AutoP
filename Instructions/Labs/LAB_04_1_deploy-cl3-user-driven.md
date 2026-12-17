---
title: 'Lab 4.1 – Deploy CL3 user-driven'
lab:
    title: 'Lab 4.1 – Deploy CL3 user-driven'
    module: 'Day 1 – Prepare, register, deploy'
---

# Lab 4.1 – Deploy CL3 user-driven

**Estimated time:** 60 minutes

> **Draft:** This lab is new and has not been run in this environment yet. If a step behaves differently, tell the trainer.

**Goal:** Deploy CL3 as Entra joined device with a deployment profile, a naming template and an enrollment status page that blocks until the Company Portal is installed.

**Why:** This is classic Autopilot end to end: registration (Lab 3.1) → group → profile → ESP → user. Every later lab changes one piece of this chain.

## Create the deployment profile

1. Intune admin center → Devices → Device onboarding → Enrollment → Windows Autopilot → **Deployment profiles** → Create profile → **Windows PC**. Name `Autopilot Finance UD`.

   | Setting | Value |
   |---|---|
   | Convert all targeted devices to Autopilot | No |
   | Deployment mode | User-Driven |
   | Join to Microsoft Entra ID as | Microsoft Entra joined |
   | Microsoft Software License Terms | Hide |
   | Privacy settings | Hide |
   | Hide change account options | Hide |
   | User account type | Standard |
   | Allow pre-provisioned deployment | No |
   | Language (Region) | German (Austria) |
   | Automatically configure keyboard | Yes |
   | Apply device name template | Yes |
   | Enter a name | {% raw %}`FIN-%RAND:5%`{% endraw %} |

   **Assignments** → Included groups → **Add groups** → `Autopilot-Finance`. Then **Create**.

2. Windows Autopilot → **Devices**: CL3 shows profile status **Not assigned** at first. The service assigns the profile once the dynamic group contains CL3 – usually within 5 to 15 minutes. **Sync** doesn't speed this up. Go on with the next steps while you wait.

## Prepare the blocking app

3. Apps → Windows → Create → **Microsoft Store app (new)** → search `Company Portal` → select it:

   | Setting | Value |
   |---|---|
   | Install behavior | System |
   | Assignment | Required → `Autopilot-Finance` |

4. Devices → Device onboarding → Enrollment → **Enrollment Status Page** → Create. Name `ESP-Finance`:

   | Setting | Value |
   |---|---|
   | Show app and profile configuration progress | Yes |
   | Show an error when installation takes longer than specified number of minutes | 60 |
   | Show custom message when time limit or error occurs | Yes – `Setup failed. Call the Smart Inc. helpdesk.` |
   | Turn on log collection and diagnostics page for end users | Yes |
   | Only show page to devices provisioned by out-of-box experience (OOBE) | Yes |
   | Install Windows quality updates (might restart the device) | No |
   | Block device use until all apps and profiles are installed | Yes |
   | Allow users to reset device if installation error occurs | Yes |
   | Allow users to use device if installation error occurs | No |
   | Block device use until required apps are installed if they are assigned to the user/device | Selected → **Company Portal** |

   **Assignments** → Included groups → **Add groups** → `Autopilot-Finance`. Then **Create**.

> **Why a device group for the ESP:** During the device phase no user is signed in yet. An ESP assigned to the device group is known from the first second; a user-targeted ESP only arrives with the user – and its blocking apps are ignored during the device ESP (Learn: Windows Autopilot known issues).

5. Back in Windows Autopilot → **Devices**, wait until CL3 shows profile status **Assigned**. Open CL3 and check **Assigned profile** = `Autopilot Finance UD`.

## Deploy CL3

6. Hyper-V Manager: start CL3 (it is still off in OOBE from Lab 3.1) and connect. OOBE downloads the Autopilot profile when it starts.
7. Watch OOBE. Note every page that appears – with a wired network and the profile above, region, keyboard, EULA and privacy pages are skipped. The work account page shows your company branding.
8. Sign in as User1 (`user1@<your tenant domain>`). Watch the enrollment status page:

   | Phase | Tracks |
   |---|---|
   | Device preparation | TPM, Entra join, MDM enrollment, preparing for policies |
   | Device setup | device-targeted policies, certificates, apps – here the Company Portal |
   | Account setup | user-targeted policies and apps after the user's first sign-in |

   Press **Ctrl+Shift+D** once while the ESP is visible: the diagnostics page shows the same phases with timings. Close it with **Continue**.

9. Skip or set up Windows Hello when prompted. Wait for the desktop.

## Find the evidence

10. On CL3, in PowerShell:

    ```powershell
    hostname
    dsregcmd /status | Select-String 'AzureAdJoined', 'DomainJoined', 'TenantName'
    Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Provisioning\Diagnostics\Autopilot'
    ```

    The registry key holds what the device downloaded from the Autopilot service – find your tenant domain (`CloudAssignedTenantDomain`) and the profile name. Event Viewer → Applications and Services Logs → Microsoft → Windows → **ModernDeployment-Diagnostics-Provider** → **Autopilot** shows the same profile settings as events.

11. Start menu: **Company Portal** is installed. User1 is a standard user: `net localgroup administrators` doesn't list User1.
12. Intune admin center → Devices → Windows → CL3 (now `FIN-xxxxx`): **Ownership** Corporate, primary user User1. Windows Autopilot → Devices → CL3: **Associated Intune device** and **Associated Entra device** are filled.

### Checkpoint

- [ ] OOBE skipped region, keyboard, EULA and privacy and showed your branding
- [ ] `hostname` returns `FIN-` plus five random characters
- [ ] `dsregcmd /status`: `AzureAdJoined : YES`, `DomainJoined : NO`
- [ ] The Company Portal was installed before the desktop appeared
- [ ] The Autopilot registry key shows your tenant domain and the profile `Autopilot Finance UD`
- [ ] You can name the three ESP phases and what each one tracks

**Note:** New ESP profiles set **Install Windows quality updates** to Yes by default. It can add restarts and much time – fine in production, too slow for the lab (Learn: Windows Autopilot What's new).

**Note:** The classic naming template allows at most 15 characters. {% raw %}`%SERIAL%`{% endraw %} is cut to fit, and Hyper-V serial numbers are long – that's why the lab uses {% raw %}`%RAND:5%`{% endraw %}. Device preparation allows names up to 63 characters (Lab 5.1).

**Note:** The name of a deployment profile doesn't accept a hyphen (lab test) – that's why the profiles are called `Autopilot Finance UD` and so on, while the Entra groups keep `Autopilot-Finance`.

**Note:** If CL3 runs a normal OOBE instead of the Autopilot pages, the profile wasn't **Assigned** when OOBE started. Don't sign in. Wait until the profile is **Assigned**, then press **Shift+F10** and run `shutdown /r /t 0` – OOBE starts over and downloads the profile again. If CL3 already reached the desktop without Autopilot, ask the trainer: the device has to be wiped from Intune (Lab 9.1 shows how), not rolled back.

<!-- Sources: Learn – User-driven Microsoft Entra join tutorial (profile settings), Set up the Enrollment Status Page (settings, phases, diagnostics), Windows Autopilot known issues (user-targeted ESP blocking apps ignored during device ESP), What's new (quality updates default). Profile table pattern from MDDMI Lab 3.4 (tested). Autopilot troubleshooting FAQ (event log path, diagnostics page conditions). Registry key Provisioning\Diagnostics\Autopilot + CloudAssignedTenantDomain = community (Michael Niehaus, Get-AutopilotDiagnostics). Lab test 2026-12-17 (Michael): hyphen not accepted in the deployment profile name. VERIFY: exact ESP setting labels; profile name value in that key. -->
