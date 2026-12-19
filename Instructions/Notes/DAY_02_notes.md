---
title: 'Day 2 notes – Migrate, customize, operate'
---

# Day 2 notes – Migrate, customize, operate

> Summary of what was covered on Day 2, with sources – not a transcript. Recommendations marked "trainer recommendation" are field experience, not Microsoft documentation. Links marked "community" point to non-Microsoft sources.

## Key takeaways

- Device preparation doesn't register the hash: after a reset nothing ties the hardware to your tenant – unless device association is used.
- Self-deploying and pre-provisioning need physical TPM 2.0 and are one-time – delete the device record before a redeploy.
- Autopilot for existing devices reinstalls a ConfigMgr client into Autopilot. The JSON makes one deployment possible but doesn't register the device.
- Hybrid join through Autopilot works with the Intune Connector for AD, a domain join profile and line of sight to a DC – possible, not recommended.
- Community tools (AutopilotBranding, companions) fill real gaps. Read the code, pin the version, treat them like your own code.
- Autopilot Reset keeps Entra join and Intune enrollment. Hybrid joined devices need a wipe.
- Troubleshoot in phase order: registration → profile → join → enrollment → ESP. The diagnostics page and the MDM diagnostics CAB cover most cases.
- Fresh Start, Autopilot Reset, Wipe and Reset this PC are all push-button resets – they take about the same time. Only Cloud rebuild leaves the local Windows behind. Pick the lightest action that fixes the problem.
- On a device that doesn't finish OOBE, Shift+F10 and two community scripts show which app or policy blocks the ESP.
- Deregister in the documented order before a device leaves the organization.

## 6. Userless and pre-provisioned

### Self-deploying mode

- No user: the TPM authenticates the device, Entra join only, only device-targeted configuration and compliance apply.
- Needs TPM 2.0 with device attestation and the vendors' attestation URLs. VMs fail with `0x800705B4`, Hyper-V vTPM included.
- One-time: before a redeploy delete the device record, or it fails with `0x80180014`.
- Fits kiosk and digital signage (kiosk profile), shared PCs (Temporary Access Pass for the first sign-in), Teams Rooms on Windows.

### Pre-provisioning

1. **Technician flow** – Windows key five times in OOBE. The screen shows profile, assigned user and a QR code with the Autopilot ID; change the device in Intune, then **Refresh** before you continue. Then TPM attestation, Entra join, enrollment, device ESP. Device-context Win32 and LOB apps install here; the device is renamed here (Entra join).
2. **Reseal** – the device shuts down, ready to ship.
3. **User flow** – user signs in, account setup, desktop.

- Needs a physical device with TPM 2.0, network, an ESP targeted to the device, and **Allow pre-provisioned deployment** = Yes (otherwise `0x80180005`).
- Known issues 2026: hybrid join technician flow – policies that need a DC to resolve conflicts fail; the report can show *Failure* with 0–1 s duration after a successful run.

Sources: Learn – [Windows Autopilot self-deploying mode](https://learn.microsoft.com/autopilot/self-deploying) · [Windows Autopilot for pre-provisioned deployment](https://learn.microsoft.com/autopilot/pre-provision) · [Windows Autopilot known issues](https://learn.microsoft.com/autopilot/known-issues) · [What's new in Windows Autopilot](https://learn.microsoft.com/autopilot/whats-new) · Demos: [Pre-provisioning](../Demos/pre-provisioning.html), [Self-deploying mode](../Demos/self-deploying-mode.html), [Device association](../Demos/device-association.html)

## 7. Existing devices and hybrid join

### Autopilot for existing devices

| Step | What happens |
|---|---|
| Profile | User-driven profile in Intune (in the lab `Autopilot Existing UD`, not assigned) |
| Export | `Get-AutopilotProfile` piped to `ConvertTo-AutopilotConfigurationJSON` (module WindowsAutopilotIntune), saved as ANSI/ASCII |
| Package | ConfigMgr package with the JSON, no program |
| Task sequence | **Windows Autopilot for existing devices** template: WinPE, format, apply Windows 11, copy the JSON offline |
| Task sequence | Remove the groups *Prepare device for Windows Autopilot* and *Setup Operating System*, delete `unattend.xml` – OOBE reads the JSON at the first boot (no ConfigMgr client, no Sysprep) |
| OOBE | Reads the JSON, Entra join, Intune, ESP, desktop |

- User-driven Entra join and hybrid join only – no self-deploying, no pre-provisioning.
- A registered device with an assigned profile uses that profile instead of the JSON.
- The JSON doesn't register the device – register it before or after, or the next reset is a plain OOBE.
- No updates, no apps, no BitLocker in the task sequence – Intune does that after OOBE.
- With personal enrollment blocked, a device registered in Windows Autopilot enrolls without a corporate identifier (lab observation); unregistered devices need one.
- User data: OneDrive known folders before the wipe. Settings: Windows settings backup and restore brings them back in OOBE (Entra join, user-driven only).
- Lab 6.0 + 7.1: the pod ConfigMgr has no Windows 11 image – the sysprepped VHDX on the lab host is captured with `New-WindowsImage` and copied into SCCM with `Copy-VMFile`; the speed-up task sequence ran in 5–7 minutes (lab observation).

### Hybrid join with Autopilot

1. **Intune Connector for AD** on a domain-joined server – current builds run as a low-privileged managed service account (`msaODJ…`); the OUs go into the connector configuration.
2. **Domain join profile** – OU and name prefix (no name template).
3. **Autopilot profile** – user-driven, Entra hybrid joined.
4. **DC line of sight** during deployment, or VPN with **Skip AD connectivity check**.
5. **Device sync** – Entra Connect or Cloud Sync brings the computer object to Entra; only then is the hybrid join complete.

- Flow: Entra join and enrollment → Intune asks the connector for an offline domain join blob → the connector creates the computer object → the blob goes back to the device → restart → domain sign-in.
- Expect two Entra device objects for one device, no Autopilot Reset (wipe, allow up to 24 hours before redeploying), no ConfigMgr client during hybrid user-driven provisioning.
- Connector events: Event Viewer → Applications and Services Logs → Microsoft → Intune → ODJConnectorService. An empty log means no request arrived – check the domain join profile assignment first.
- The account setup phase of the ESP pops up sign-in windows until device sync has completed the hybrid join. Lab 7.2 turns the user ESP off (`SkipUserStatusPage`). About 10 minutes after the first sign-in the hybrid join is done; sign in again and single sign-on works (lab observation).

Sources: Learn – [Windows Autopilot deployment for existing devices](https://learn.microsoft.com/autopilot/existing-devices) · [Enable backup and restore for Windows devices](https://learn.microsoft.com/intune/device-enrollment/windows/enable-backup-restore) · [Deploy Microsoft Entra hybrid joined devices with Intune and Windows Autopilot](https://learn.microsoft.com/autopilot/windows-autopilot-hybrid) · [Create and assign a user-driven hybrid join Autopilot profile](https://learn.microsoft.com/autopilot/tutorial/user-driven/hybrid-azure-ad-join-autopilot-profile) · [Configure device sync with Microsoft Entra Cloud Sync](https://learn.microsoft.com/entra/identity/hybrid/cloud-sync/device-sync) · [Troubleshoot the Enrollment Status Page](https://learn.microsoft.com/troubleshoot/mem/intune/device-enrollment/understand-troubleshoot-esp) · [Windows Autopilot known issues](https://learn.microsoft.com/autopilot/known-issues)

## 8. Community customizations

### House rules (trainer recommendation)

- Mark community tools as community – not supported by Microsoft.
- Read the code and the configuration before it runs as SYSTEM in OOBE.
- Pin a version, test it in a lab ring, know the maintainer. Prefer tools that use documented APIs.

### AutopilotBranding

- Community project by Michael Niehaus (MIT license). Since 4.0 a PowerShell module with a JSON project (`AutopilotBranding.json`), a builder UI (`ShowBuilder.cmd`), a headless builder (`makeapp.cmd`) and a web builder.
- About 40 tasks (`*-AB*` cmdlets): wallpaper, lock screen, time zone, Start alignment, Widgets, search box, provisioned app removal, OEM info, registered owner, first sign-in animation, optional WinGet packages.
- Deploy as Win32 app in system context, blocking app in the ESP. The script makes no changes once OOBE is complete, unless started with `-Force`. Log: `%ProgramData%\Microsoft\AutopilotBranding`.
- Package the `Output` folder with the Win32 Content Prep Tool – the `.intunewin` from `makeapp.cmd` didn't upload in our tenant (lab observation). `Disable-ABDesktopSpotlight` keeps Spotlight from replacing the wallpaper.
- A required app that isn't on the ESP blocking list installs only after the ESP (user-driven) – that's how Lab 8.1 keeps the language pack out of the way.
- Watch outs: .NET 3.5 fails on Windows 11 24H2 with `0x80070020` (off by default); long update and download tasks can push the ESP past its timeout; review the app removal list.

### Autopilot companion

- Use: set group tag, assigned user and name before handover; helpdesk without full Intune admin rights; bulk work.
- Options: Microsoft's Windows Autopilot Companion (2019) is outdated; Autopilot Companion Power App (community, Mike Meier); the course companion in the Toolbox – a single page with delegated Graph and a barcode scanner.

| Action | Microsoft Graph |
|---|---|
| Find by serial | `GET windowsAutopilotDeviceIdentities` with `contains(serialNumber,'…')` |
| Find by group tag | `contains(groupTag,'…')`, exact match in the client – `groupTag eq` returns HTTP 400 (lab observation) |
| Pre-provisioning QR code | JSON with `ZtdId` = id of the Autopilot device: `GET windowsAutopilotDeviceIdentities/{ZtdId}` (community: Mike Meier's companion) |
| Set group tag, display name, user | `POST …/{id}/updateDeviceProperties` |
| Device association QR code (`devicelink:/1/?sn=…&data=…`) | `POST beta/deviceManagement/tenantAssociatedDevices/importTenantAssociatedDevice` with `deviceLink` – undocumented (community: AutopilotQR) |
| Permission | `DeviceManagementServiceConfig.ReadWrite.All` (delegated) |

- Field quirk: `$select` on `windowsAutopilotDeviceIdentities` returned HTTP 500 in our tenant; `$filter` with `contains` works.
- Name and user changes take effect the next time the device runs OOBE – on the pre-provisioning screen after **Refresh**.

Sources: community – [AutopilotBranding (Michael Niehaus)](https://github.com/mtniehaus/AutopilotBranding) · Learn – [updateDeviceProperties](https://learn.microsoft.com/graph/api/intune-enrollment-windowsautopilotdeviceidentity-updatedeviceproperties?view=graph-rest-1.0) · [windowsAutopilotDeviceIdentity resource type](https://learn.microsoft.com/graph/api/resources/intune-enrollment-windowsautopilotdeviceidentity?view=graph-rest-1.0)

## 9. Lifecycle

### The recovery ladder

Where the actions share a path and where they split: [Appendix – Recovery actions](../Appendix.html#recovery-actions--where-the-paths-split).

| Action | What it does | Started by | What remains |
|---|---|---|---|
| Quick machine recovery | WinRE fetches a fix from Windows Update when Windows doesn't boot | Automatic after boot failures | Everything |
| Point-in-time restore (preview) | Rolls the whole PC back to a VSS restore point, at most 72 hours | User or admin in WinRE, BitLocker key needed | State of the restore point |
| Autopilot Reset | Removes user data, apps and settings, reapplies the configuration | Intune or Ctrl+Win+R | Entra join, enrollment, Wi-Fi |
| Wipe | Reset this PC (Remove everything) | Intune | Nothing personal; language packs a user used stay |
| Cloud rebuild | Reinstalls Windows with image and drivers from Windows Update, then OOBE and Autopilot | Settings → System → Recovery → **Rebuild PC**, WinRE, Recovery CSP | Nothing local; settings come back with Windows settings backup and restore |

- Point-in-time restore is Off by default on managed devices; Recovery CSP `PointInTimeRestore` sets frequency and retention in minutes. Frequency and retention need Enterprise per the point-in-time restore page (the CSP also lists Pro and Education).
- Fresh Start is a push-button reset with the preinstalled (OEM) apps left out. *Reinstall now* (Settings → System → Recovery → Fix problems using Windows Update) repairs Windows and keeps apps, files and settings, but is hidden when updates are managed by policy.
- Cloud rebuild in the lab is started from WinRE (Troubleshoot → Cloud rebuild) – Settings didn't show *Rebuild PC* on CL5 although WinRE offered it (lab observation).
- Cloud rebuild needs the Windows 11 minimum hardware – a VM with 3 GB RAM fails with `0xC1900200`, with 4 GB the install later failed with `0x8007000E` (lab observation; the lab uses CL5 with 6 GB).
- Cloud rebuild: *Remove & sanitize files* asks the storage hardware for a secure erase (October 2026 non-security update). Starting it with a custom OMA-URI isn't supported yet.
- Windows settings backup and restore (formerly Windows Backup for Organizations): backup on by default from Windows 11 26H2 (policy *Enable Windows Backup* for older versions), backup every eight days or manually; restore page in OOBE needs **Show restore page** = On (tenant setting, applied at enrollment), Entra join and user-driven Autopilot.

### Autopilot Reset

- Removes personal files, apps and settings and reapplies the original settings. Keeps Entra join, Intune enrollment, Wi-Fi, provisioning packages and SCEP certificates.
- Under the hood a push-button reset: Windows is rebuilt from the WinSxS store, user data and non-Microsoft apps are removed – about as slow as a wipe.
- Entra joined devices only – hybrid joined devices need a wipe.
- Needs Windows RE: `reagentc /enable` – otherwise `0x80070032`.
- Required apps aren't tracked on the ESP after a reset – they install after sign-in.

| | Local | Remote |
|---|---|---|
| Started by | Local administrator, Ctrl+Win+R on the lock screen | Intune admin |
| Needs | Device restriction **Autopilot Reset** allowed | Intune Service Administrator |
| Primary user | Not updated | Removed, the next user becomes primary user |
| Use | Classroom, shared devices | Repurposing for a new user |

### Owner change and reuse

- Since 2309 a new primary user can't self-serve the BitLocker recovery key of a reused Autopilot device – a remote Autopilot Reset or changing the primary user first keeps self-service working.
- Motherboard swap: no re-enrollment; register the new board for future resets.
- Self-deploying and pre-provisioned devices: delete the device record before redeploying.
- Leaving the organization: deregister, remove device association on the device.

Sources: Learn – [Windows device recovery framework](https://learn.microsoft.com/windows/configuration/windows-device-recovery-framework) · [Quick machine recovery](https://learn.microsoft.com/windows/configuration/quick-machine-recovery/) · [Point-in-time restore for Windows](https://learn.microsoft.com/windows/configuration/point-in-time-restore) · [Cloud rebuild](https://learn.microsoft.com/windows/configuration/cloud-rebuild/) · [Windows settings backup and restore](https://learn.microsoft.com/windows/configuration/windows-backup/) · [Push-button reset](https://learn.microsoft.com/windows-hardware/manufacture/desktop/push-button-reset-overview) · [How push-button reset features work](https://learn.microsoft.com/windows-hardware/manufacture/desktop/how-push-button-reset-features-work) · [Repair the current version of Windows 11 (Reinstall now)](https://learn.microsoft.com/troubleshoot/azure/virtual-machines/windows/in-place-system-upgrade#repair-the-current-version-of-windows-11-reinstall-now) · [Windows Autopilot Reset](https://learn.microsoft.com/autopilot/windows-autopilot-reset) · [What's new in Windows Autopilot](https://learn.microsoft.com/autopilot/whats-new) · [Remove association from a device](https://learn.microsoft.com/autopilot/device-preparation/device-association/remove-association)

## 10. Troubleshooting

### Phase order

1. **Registration** – is the device in the Autopilot service of this tenant?
2. **Profile** – assigned, downloaded, which settings arrived?
3. **Join** – Entra or hybrid join done?
4. **Enrollment** – enrolled in Intune, right restrictions?
5. **ESP** – which app or policy blocks or times out?

### Evidence

| Source | What you get |
|---|---|
| Diagnostics page (**Ctrl+Shift+D**) | Windows 11, user-driven: network, settings, enrollment status, log export |
| `mdmdiagnosticstool.exe -area Autopilot -cab <file>` | CAB with event logs and registry; physical devices add `TPM` |
| Intune collected diagnostics | Automatic on Autopilot failure, kept 28 days |
| Event logs | ModernDeployment-Diagnostics-Provider/Autopilot, DeviceManagement-Enterprise-Diagnostics-Provider/Admin, Provisioning-Diagnostics-Provider/Admin, User Device Registration/Admin |
| Registry | `HKLM\SOFTWARE\Microsoft\Provisioning\Diagnostics\Autopilot` (profile) |

- `Get-AutopilotDiagnostics` (community script, PowerShell Gallery) reads a CAB on any device; `Get-AutopilotDiagnosticsCommunity` (Andrew Taylor) builds on it and also shows ESP apps and policies.

### Error codes and symptoms

| Code or symptom | Meaning |
|---|---|
| `0x800705B4` | Timeout – self-deploying on a VM or without TPM 2.0; ESP timeout |
| `0x801c03ea` | TPM attestation failed |
| `0x80180014` | Redeploy of a self-deploying or pre-provisioned device – delete the record |
| `0x80180005` | Pre-provisioning not allowed in the profile |
| `0x80070032` | Autopilot Reset without Windows RE |
| Import error 806/808 | Device already registered in this or another tenant |
| Language and keyboard pages appear although hidden | No network at OOBE start, or Wi-Fi |
| OOBE shows another organization's profile | Serial registered in another tenant (cloned VM, lab observation) |
| CSV import fails | File edited in Excel |
| VM hangs at *Preparing your device for mobile management* | Less than 2 vCPUs or 4 GB RAM |

### Community scripts in OOBE (Shift+F10)

| Script | Shows |
|---|---|
| `Get-AutopilotDiagnosticsCommunity` (Andrew Taylor) | Autopilot profile, ESP tracking of apps and policies with status |
| `Get-IntuneManagementExtensionDiagnostics` (Petri Paavola) | IME timeline of Win32 apps and scripts with exit codes; `-ShowLogViewerUI` = log viewer without CMTrace |

- Load both with `Save-Script -Name … -Repository PSGallery -Path C:\ProgramData\Troubleshoot -Force` after `Set-ExecutionPolicy -Scope Process Bypass` and the NuGet provider.
- Exit code 0 plus *not detected* = the detection rule is wrong, not the app.

Sources: Learn – [Step by step tutorial for Windows Autopilot Reset](https://learn.microsoft.com/autopilot/tutorial/reset/autopilot-reset-overview#how-windows-autopilot-reset-works) · [Windows Autopilot troubleshooting FAQ](https://learn.microsoft.com/autopilot/troubleshooting-faq) · [Windows Autopilot known issues](https://learn.microsoft.com/autopilot/known-issues) · [Troubleshoot the Enrollment Status Page](https://learn.microsoft.com/troubleshoot/mem/intune/device-enrollment/understand-troubleshoot-esp) · [Collect diagnostics from a Windows device](https://learn.microsoft.com/intune/device-management/actions/collect-diagnostics) · [Collect MDM logs](https://learn.microsoft.com/windows/client-management/mdm-collect-logs)
