---
title: 'Lab 8.1 – Brand the OOBE'
lab:
    title: 'Lab 8.1 – Brand the OOBE'
    module: 'Day 2 – Migrate, customize, operate'
---

# Lab 8.1 – Brand the OOBE

**Estimated time:** 45 minutes

> **Draft:** This lab is new and has not been run in this environment yet. If a step behaves differently, tell the trainer.

**Goal:** Build an AutopilotBranding 4.x package with your own choice of tasks, deliver it as a blocking app in the ESP and redeploy CL5, so that the first desktop already looks like your company.

**Why:** Autopilot itself only hides OOBE pages and names the device. Everything users see on their first desktop – wallpaper, Start and taskbar, removed consumer apps, time zone, OEM support info – comes from what runs during the ESP. Michael Niehaus' AutopilotBranding (community, MIT license) bundles about 40 such tweaks. Since version 4.0 it's a PowerShell module with a JSON project, a builder UI and a headless builder that produces the `.intunewin` file.

## Start the wipe of CL5

1. Intune admin center → Devices → Windows → `AT-xxxxx` (CL5) → **Wipe** → **Reset device and remove all data** → confirm. CL5 resets Windows in the background and comes back to OOBE after 15 to 30 minutes – still in German, because the reset keeps language packs that a user has used. Leave it in OOBE and don't sign in yet. A wipe needs Windows RE: if nothing happens, check `reagentc /info` on CL5 (Lab 9.1).

## Part A – Build the package

2. On **SCCM**, open the releases page <https://github.com/mtniehaus/AutopilotBranding/releases> and download the source ZIP of the latest 4.x release. Extract it to `C:\Software\AutopilotBranding` and unblock the files:

   ```powershell
   Get-ChildItem C:\Software\AutopilotBranding -Recurse | Unblock-File
   ```

3. Read the change history at the end of `README.md`. Note the version you use – your package is the reference for questions after the course.

4. Open the builder for a new project. In a command prompt (not Windows Terminal) in the extracted folder run:

   ```text
   ShowBuilder.cmd C:\Software\AutopilotBranding\Project-Lab
   ```

   The project folder gets `AutopilotBranding.json` (your configuration) and `Assets\` (copies of the sample files, which you can replace).

5. Every task is a cmdlet that you switch on or off and give parameters. Configure at least these tasks:

   | Task | Setting in the lab | What you see later |
   |---|---|---|
   | `Set-ABTheme` | Keep the sample wallpaper or replace it in `Assets\` | Wallpaper for every new user |
   | `Set-ABLockScreen` | Sample image | Lock screen image |
   | `Set-ABTimeZone` | `W. Europe Standard Time` | Clock correct before the first sign-in |
   | `Set-ABStartAlignment` | Left | Start button on the left |
   | `Hide-ABWidgets` | Enabled | No Widgets button |
   | `Set-ABSearchBoxMode` | Icon only | Search icon instead of the search box |
   | `Remove-ABProvisionedApps` | Default app list – read it | Fewer consumer apps in Start |
   | `Disable-ABEdgeDesktopShortcut` | Enabled | No Edge icon on the desktop |
   | `Set-ABOEMInfo` | Your company name and a support URL | Settings → System → About shows your support info |
   | `Set-ABRegisteredOwner` | Your company name | `winver` shows it |
   | `Disable-ABFirstLogonAnimation` | Enabled | No "Hi" animation at the first sign-in |

6. Leave these tasks **disabled** and write down why:

   | Task | Why it stays off in this lab |
   |---|---|
   | `Rename-ABComputer` | The deployment profile already names the device (Lab 4.2). Two naming mechanisms fight each other. |
   | `Set-ABEnterpriseEdition` | Edition upgrades belong to licensing (subscription activation), not to branding. |
   | `Remove-ABInstalledPrograms`, `Remove-ABOffice` | Removing programs needs a tested list per hardware model. `Remove-ABInstalledPrograms` is disabled by default for that reason. |
   | `Install-ABWinGetPackages`, `Update-ABEdge`, `Update-ABApps` | Downloads in the ESP cost minutes. |

7. Save the project, close the builder and build the package content headless. `makeapp.cmd` writes module, assets and runner script to `Project-Lab\Output`:

   ```text
   makeapp.cmd C:\Software\AutopilotBranding\Project-Lab
   ```

   Package `Output` with the Win32 Content Prep Tool from Lab 4.2 – the `.intunewin` that `makeapp.cmd` creates doesn't upload to Intune:

   ```text
   C:\Software\IntuneWinAppUtil\IntuneWinAppUtil.exe -c C:\Software\AutopilotBranding\Project-Lab\Output -s AutopilotBranding.ps1 -o C:\Software\Output -q
   ```

   The result is `C:\Software\Output\AutopilotBranding.intunewin`.

<!-- Lab 2026-12-18 (Michael): makeapp.cmd .intunewin (SvRooij.ContentPrep.Cmdlet) - portal never starts the upload, no error, two PCs; IntuneWinAppUtil package of Output uploads fine. VERIFY: runner file name in Output = AutopilotBranding.ps1. -->

## Part B – Deliver it in the ESP

8. Intune admin center → **Apps** → **Windows** → **Add** → **Windows app (Win32)**. Upload `AutopilotBranding.intunewin`.

   | Setting | Value |
   |---|---|
   | Name | `Autopilot Branding` |
   | Publisher | `Michael Niehaus (community)` |
   | Install command | `powershell.exe -noprofile -executionpolicy bypass -file .\AutopilotBranding.ps1` |
   | Uninstall command | `cmd.exe /c del %ProgramData%\Microsoft\AutopilotBranding\AutopilotBranding.ps1.tag` |
   | Install behavior | System |
   | Detection rule | File – path `%ProgramData%\Microsoft\AutopilotBranding`, file `AutopilotBranding.ps1.tag`, **File or folder exists** |
   | Assignment | Required – `Autopilot-Austria` |

   The uninstall command only deletes the tag file: the branding itself can't be undone. That's by design.

9. Open `ESP-Austria` from Lab 4.2 → **Properties** → **Settings** → **Block device use until required apps are installed** → **Selected** → remove **German (Austria) language and region**, add `Autopilot Branding`.

10. Before you deploy, check all three: `ESP-Austria` → **Properties** lists `Autopilot Branding` as blocking app; the app is **Required** for `Autopilot-Austria`; CL5 is still a member of that group in Entra ID. Device install status stays empty until CL5 enrolls again.

## Part C – Redeploy CL5

11. Hyper-V Manager: restart CL5 in OOBE, so it fetches the current profile and ESP. Deploy as User2 as in Lab 4.2.
12. During the **Device setup** phase of the ESP, expand **Apps** – `Autopilot Branding` is listed and blocks until it's done.
13. After sign-in, compare with your notes from Lab 4.2: wallpaper, Start alignment, search icon, missing Widgets button, no Edge desktop icon, **Settings** → **System** → **About** support info, time zone.
14. Read the log. The script runs in system context during OOBE, and the log tells you which task did what:

    ```powershell
    Get-Content "$env:ProgramData\Microsoft\AutopilotBranding\AutopilotBranding.log" -Tail 60
    ```

15. Think about the assignment: the runner script makes no changes when OOBE has already completed, unless you start it with `-Force`. What does that mean for an existing device that receives the app later?

### Checkpoint

- [ ] `AutopilotBranding.intunewin` built from your own project
- [ ] Autopilot Branding listed as blocking app in the device phase of the ESP
- [ ] At least five customizations visible on CL5 after the redeploy
- [ ] `AutopilotBranding.log` read, and you can name the task behind each change

**Community:** AutopilotBranding is a community project by Michael Niehaus (MIT license), not a Microsoft product. Pin the version you tested and read the change history before you update – the 4.0 release replaced `Config.xml` with the JSON project format (the builder can import an old `Config.xml`).

**Note:** Known issue reported by the author: installing .NET 3.5 fails on Windows 11 24H2 with `0x80070020`, so the default configuration doesn't install it. If a deployment times out in the ESP, the last task that started in the log is your suspect.

**Why a blocking app:** If the branding isn't in the ESP's blocking list, the user may reach the desktop before it ran – and the script quits when it detects that OOBE is over.
