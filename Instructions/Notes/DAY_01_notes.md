---
title: 'Day 1 notes – Prepare, register, deploy'
---

# Day 1 notes – Prepare, register, deploy

> Summary of what was covered on Day 1, with sources – not a transcript. Recommendations marked "trainer recommendation" are field experience, not Microsoft documentation. Links marked "community" point to non-Microsoft sources.

## Key takeaways

- There are two products with one name: **Windows Autopilot** (hardware hash, deployment profile, enrollment status page) and **Autopilot device preparation** (no registration, policy follows the user). Classic Autopilot still covers more scenarios.
- Entra join is the target for new devices. Hybrid join through Autopilot works, but Microsoft doesn't recommend it – treat it as a bridge.
- Most Autopilot failures are prepared in the tenant: MDM user scope, branding, join permissions, enrollment restrictions and RBAC come before the first device.
- Once personal Windows enrollment is blocked, a device needs a corporate identity: Autopilot registration, a corporate identifier or device association.
- Production devices are registered by the OEM or partner. The hash upload through Intune is for testing and existing devices.
- The group tag is `[OrderID]` on the Entra device object – build dynamic groups on it, and only on Autopilot attributes.
- A device downloads its profile when OOBE starts. Profile not **Assigned** yet → plain OOBE.
- The ESP decides what is really there at first sign-in. Target ESPs to device groups.
- The profile setting **Language (Region)** only selects a language that is already in the image. A blocking Win32 app installs one.

## 0. Kickoff and lab orientation

- Each participant has an own pod and an own Microsoft 365 E3 or E5 tenant – nothing is shared.
- Pod: DC1 (smart.etc), SCCM, SRV1, CL1 (domain joined ConfigMgr client, not hybrid, not in Intune), CL3 and CL4 in OOBE, CL5 and CL6 in OOBE with an English (US) image.
- No checkpoints: every device runs a fresh OOBE once. A second deployment goes through Autopilot Reset or an Intune wipe – as in production.
- Cloned VMs (CL1, CL2) get a new BIOS serial number and BIOS GUID first. Lab observation: a cloned VM that was registered in another tenant picked up that tenant's profile in OOBE. A device registered in another tenant can't be imported (error 808).
- Learn asks for at least 2 vCPUs and 4 GB RAM for Autopilot VMs. The pod VMs run with 4 vCPUs and 3 GB (lab-tested); CL5 gets 6 GB for the language pack in Lab 4.2.
- What a VM can't show: self-deploying mode, pre-provisioning and device association need a physical device with TPM 2.0 (VMs fail with `0x800705B4`, Hyper-V vTPM included) – trainer demos on Day 2.

Sources: Learn – [Windows Autopilot known issues](https://learn.microsoft.com/autopilot/known-issues) · [Windows Autopilot requirements](https://learn.microsoft.com/autopilot/requirements) · [Windows Autopilot self-deploying mode](https://learn.microsoft.com/autopilot/self-deploying) · [Device association FAQ](https://learn.microsoft.com/autopilot/device-preparation/device-association/faq)

## 1. Autopilot in 2027

### From image to transformation

- Image-based deployment builds and maintains a custom image, drivers per model, updates per month, and touches every device.
- Autopilot uses the OEM image as delivered and transforms it in OOBE: Entra join (or hybrid join), automatic Intune enrollment (needs Entra ID P1), groups by profile and group tag, OOBE customization, and later Autopilot Reset.
- Autopilot doesn't install Windows – except Autopilot for existing devices, where a ConfigMgr task sequence does.

### Two products

| | Windows Autopilot | Autopilot device preparation |
|---|---|---|
| Modes | User-driven, pre-provisioned, self-deploying, existing devices | User-driven, automatic (Windows 365) |
| Join types | Entra join, Entra hybrid join | Entra join only |
| Registration before deployment | Yes – hardware hash | No – optional device association |
| Admin configures | Deployment profile + ESP | Policy + device group owned by Intune Provisioning Client |
| Windows | 10 and 11 | 11 only |

- Classic Autopilot only: pre-provisioning, self-deploying, existing devices, reset, hybrid join, co-management, blocking the desktop until user configuration is applied.
- Device preparation only: no pre-staging, near real-time monitoring, Win32 and LOB apps in the same deployment.
- 2026 in device preparation: up to 25 apps per policy, managed installer during OOBE, automatic mode for Windows 365, device association with a TPM-backed tenant marker and OOBE customization, Enterprise App Management auto-update apps as blocking apps, unique names per associated device, desktop onboarding in Company Portal.
- Trainer assessment: without device association, OOBE on Pro still asks personal or work use, and users get it wrong. For bulk rollouts today, classic Autopilot with OEM or partner registration. Watch the roadmap.

### Hybrid join

- Microsoft recommends new devices as cloud-native Entra joined – hybrid join isn't recommended, also not through Autopilot.
- Practical path: new devices Entra joined, existing devices stay hybrid until replaced. Autopilot for existing devices moves a device to Entra join – by reinstalling it.

Sources: Learn – [Overview of Windows Autopilot](https://learn.microsoft.com/autopilot/overview) · [Compare Windows Autopilot device preparation and Windows Autopilot](https://learn.microsoft.com/autopilot/device-preparation/compare) · [What's new in Windows Autopilot device preparation](https://learn.microsoft.com/autopilot/device-preparation/whats-new) · [Windows Autopilot scenarios](https://learn.microsoft.com/autopilot/tutorial/autopilot-scenarios) · [Microsoft Entra joined vs. hybrid joined in cloud-native endpoints](https://learn.microsoft.com/intune/solutions/cloud-native-endpoints/entra-join-types) · [Overview of Windows Autopilot device association](https://learn.microsoft.com/autopilot/device-preparation/device-association/overview)

## 2. Tenant preparation

### One-time configuration

1. **MDM user scope** – automatic Intune enrollment for the users who deploy devices.
2. **Company branding** – logo and text on the OOBE sign-in page; required for **Hide change account options**.
3. **Join permissions** – who may join devices to Entra ID, device limit per user.
4. **Enrollment restrictions** – block personally owned Windows devices.
5. **RBAC** – who registers devices, who creates profiles and policies.

### Corporate or personal?

| Method | Works with | Note |
|---|---|---|
| Autopilot registration (hardware hash) | Windows Autopilot | Registered devices count as corporate |
| Corporate identifiers (manufacturer, model, serial) | Device preparation, other enrollments | Upload in Intune before enrollment |
| Device association | Device preparation | Physical devices only, marks the device corporate automatically |

- Autopilot for existing devices and device preparation count as personal at enrollment unless a corporate identifier matches – plan identifiers when personal enrollment is blocked.

### Roles and network

| Task | Role or permission |
|---|---|
| Register and manage Autopilot devices | Intune Administrator, Policy and Profile Manager, or a custom role with the Enrollment programs permissions |
| Device preparation policy | Enrollment time device membership assignment |
| Remote Autopilot Reset | Intune Service Administrator |
| Hash upload with a script (`-Online`) | Consent for Microsoft Graph PowerShell on first use |

- The device needs internet in OOBE. Self-deploying and pre-provisioning need the TPM vendors' attestation URLs.
- Hiding the language and keyboard pages needs Ethernet – on Wi-Fi the pages show.
- "Something went wrong" in OOBE: usually blocked Entra or Microsoft account URLs.

Sources: Learn – [Configure Windows Autopilot profiles](https://learn.microsoft.com/autopilot/profiles) · [Add Windows corporate identifiers](https://learn.microsoft.com/intune/device-enrollment/add-corporate-identifiers) · [Manually register devices with Windows Autopilot](https://learn.microsoft.com/autopilot/add-devices) · [Windows Autopilot requirements](https://learn.microsoft.com/autopilot/requirements) · [Windows Autopilot troubleshooting FAQ](https://learn.microsoft.com/autopilot/troubleshooting-faq)

## 3. Registration

### Three ways into the service

| Path | Who registers | Use |
|---|---|---|
| OEM | Manufacturer at shipment | New devices, production |
| Partner Center (reseller, CSP) | Partner with delegation | New devices, production |
| Intune import (hardware hash) | You | Testing, existing devices, limited scenarios |

### Four ways to collect the hash

- `Get-WindowsAutopilotInfo` (or the community fork `Get-WindowsAutopilotInfoCommunity`) on a running device or in OOBE (Shift+F10) – CSV or direct upload with `-Online`, optional group tag.
- ConfigMgr hardware inventory → report **Hardware - General → Windows Autopilot Device Information** – no touch, needs a reporting services point.
- Diagnostics page in Windows 11 OOBE (**Ctrl+Shift+D**) → export.
- Settings → Accounts → Access work or school → **Export your management log files**.
- CSV rules: at most 500 devices per file, ANSI, headers exactly as documented, never edited in Excel.

### From import to profile

1. Import (OEM, partner or CSV) → 2. Intune syncs → 3. Entra device object with the serial number as name, `[ZTDId]` and `[OrderID]:<tag>` in `physicalIds` → 4. dynamic group → 5. profile **Assigned**. Plan for minutes between the steps.

```text
(device.devicePhysicalIDs -any (_ -startsWith "[ZTDid]"))
(device.devicePhysicalIds -any (_ -eq "[OrderID]:Finance"))
(device.devicePhysicalIds -any (_ -eq "[PurchaseOrderId]:76222342342"))
```

- Only Autopilot attributes exist before enrollment – other attributes may not be there in time.
- **Convert all targeted devices to Autopilot** registers Intune devices in the assigned groups; it doesn't change the join type.
- Deleting a device in Windows Autopilot devices removes the registration; management continues. Deregister before a device leaves the organization – or the next owner gets your profile.

Sources: Learn – [Windows Autopilot registration overview](https://learn.microsoft.com/autopilot/registration-overview) · [Manually register devices with Windows Autopilot](https://learn.microsoft.com/autopilot/add-devices) · [Create device groups for Windows Autopilot](https://learn.microsoft.com/autopilot/enrollment-autopilot) · [How to prepare internet-based devices for co-management](https://learn.microsoft.com/intune/configmgr/comanage/how-to-prepare-win10) · [Windows Autopilot FAQ](https://learn.microsoft.com/autopilot/faq)

## 4. Deployment profiles, ESP and languages

### Deployment profile

| Setting | Note |
|---|---|
| Deployment mode | User-driven or self-deploying (no user, device-targeted compliance only) |
| Join to Microsoft Entra ID as | Entra joined or hybrid joined; self-deploying is Entra joined only |
| License terms, privacy settings | Privacy hidden: location services off by default |
| Hide change account options | Needs company branding |
| User account type | Administrator adds the user to local Administrators |
| Allow pre-provisioned deployment | No + Windows key five times fails with `0x80180005` |
| Language (Region), keyboard | Needs Ethernet |
| Apply device name template | Entra join only; up to 15 characters, {% raw %}`%SERIAL%`{% endraw %} or {% raw %}`%RAND:x%`{% endraw %} |

- Assign profiles to device groups. With **All Devices**, exclusions don't work.
- A registered device without an assigned profile gets the default profile.
- The device keeps what it received in `HKLM\SOFTWARE\Microsoft\Provisioning\Diagnostics\Autopilot`.
- Hybrid join: only a name prefix in the domain join profile. Device preparation with device association: names up to 63 characters.

### Enrollment status page

| Phase | Tracks |
|---|---|
| Device preparation | Entra join, Intune enrollment, preparing for management |
| Device setup | Device-targeted policies, certificates, apps |
| Account setup | User-targeted policies and apps after sign-in |

- **Block device use until all / selected apps are installed** decides what is there at first sign-in. Raise the time limit for long Win32 installs.
- **Install Windows quality updates**: Yes in new profiles, No in existing ones until edited – adds time and restarts.
- **Turn on log collection and diagnostics page** enables **Ctrl+Shift+D** and **Collect logs**.
- Target ESP profiles to device groups – a user-targeted ESP's blocking apps are ignored during the device phase.
- Recent improvements: Enterprise App Catalog and auto-update apps as blocking apps, more install retries, automatic diagnostics collection on failures (kept 28 days).

### One image, many languages

| Source | What it does |
|---|---|
| Profile setting **Language (Region)** | Selects a language that is already in the image – installs nothing |
| OEM multi-language image | Several language packs preinstalled, `Oobe.xml` per region |
| Win32 app in the ESP | `Install-Language` downloads the language pack during device setup |
| User installs later | Settings → Time & language, per user |
| LanguagePackManagement CSP | Install through an Execute node – Learn lists it for Windows Insider Preview only |

- Lab pattern (Lab 4.2): one region = one group tag, dynamic group, profile, app parameter set and ESP.
- The app runs as SYSTEM before the first user profile exists: `Install-Language -CopyToSettings`, `Set-SystemPreferredUILanguage`, region and keyboard for SYSTEM, then `Copy-UserInternationalSettingsToSystem -WelcomeScreen $true -NewUser $true` (Windows 11, takes effect after restart). Exit code 3010 = soft reboot.
- Win32 app commands run as 32-bit process – start PowerShell from `%SystemRoot%\Sysnative`.
- Windows 11 removes preinstalled languages that no user has used (scheduled task `LPRemove`); the system preferred UI language stays.

Sources: Learn – [Configure Windows Autopilot profiles](https://learn.microsoft.com/autopilot/profiles) · [Accounts CSP (name macros)](https://learn.microsoft.com/windows/client-management/mdm/accounts-csp) · [Set up the Enrollment Status Page](https://learn.microsoft.com/intune/device-enrollment/windows/setup-status-page) · [Troubleshoot the Enrollment Status Page](https://learn.microsoft.com/troubleshoot/mem/intune/device-enrollment/understand-troubleshoot-esp) · [What's new in Windows Autopilot](https://learn.microsoft.com/autopilot/whats-new) · [Install-Language](https://learn.microsoft.com/powershell/module/languagepackmanagement/install-language) · [Copy-UserInternationalSettingsToSystem](https://learn.microsoft.com/powershell/module/international/copy-userinternationalsettingstosystem) · [LanguagePackManagement CSP](https://learn.microsoft.com/windows/client-management/mdm/language-pack-management-csp)

## 5. Autopilot device preparation

### How it works

1. User signs in in OOBE → Entra join and Intune enrollment.
2. The device is added to the device group owned by **Intune Provisioning Client** (`f1346770-5b25-470b-88bd-d5744ab7952c`).
3. Apps and scripts of the policy install (up to 25 apps, system context) while a progress page shows the percentage.
4. Desktop – everything else arrives afterwards.

| Object | Detail |
|---|---|
| Device group | Assigned group, owner Intune Provisioning Client, not role-assignable |
| User group | Users who may run the deployment |
| Policy | Mode, join, account type, apps, scripts, timeout, device group |
| Apps and scripts | Assigned to the device group |
| RBAC | Enrollment time device membership assignment |

### Corporate identifiers or device association

| | Corporate identifiers | Device association |
|---|---|---|
| What | Manufacturer, model, serial uploaded to Intune | TPM-backed tenant marker written to UEFI |
| OOBE customization | No | Language, keyboard, EULA, privacy, name template |
| Policy follows | The user | The device |
| Hardware | Any | Physical Windows 11 with TPM 2.0 |

- OOBE settings in the device preparation policy apply only to associated devices.
- Device association today: one device per CSV, upload only through Intune (OEM and partner announced for the future), no VMs, NTFS USB drive for the export. Removal only on the device with a script – a reset keeps the marker.
### Desktop onboarding in Company Portal (December 2026)

- After the first sign-in the Company Portal opens by itself and shows the required apps still installing plus the compliance state – non-blocking, ends with **You're all set!** when the device is compliant and all tracked apps are Installed or Failed.
- Needs Company Portal 11.2.2099.0 or later, System context, Required to the policy's device group **and** selected under Apps in the policy; setting *Automatically launch the Company Portal app and display status for remaining configuration* = Yes. No device association needed.
- Keep only essential apps in the policy, everything else Required to the device group. Available apps aren't tracked.

- Monitoring: deployment report under Devices → Monitor, near real time. Device not added to the device group: check owner, role-assignable flag and the RBAC permission.

Sources: Learn – [Overview of Windows Autopilot device preparation](https://learn.microsoft.com/autopilot/device-preparation/overview) · [Device preparation user-driven Entra join workflow](https://learn.microsoft.com/autopilot/device-preparation/tutorial/user-driven/entra-join-workflow) · [Create a Windows Autopilot device preparation policy](https://learn.microsoft.com/autopilot/device-preparation/tutorial/user-driven/entra-join-autopilot-policy) · [Associate devices](https://learn.microsoft.com/autopilot/device-preparation/tutorial/user-driven/entra-join-device-association) · [Device association FAQ](https://learn.microsoft.com/autopilot/device-preparation/device-association/faq) · [Device preparation known issues](https://learn.microsoft.com/autopilot/device-preparation/known-issues) · [Configure the desktop onboarding experience in Company Portal](https://learn.microsoft.com/autopilot/device-preparation/desktop-onboarding)
