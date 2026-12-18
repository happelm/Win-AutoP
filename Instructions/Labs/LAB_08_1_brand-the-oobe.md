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

## Part A – Build the package

1. On **SCCM**, open the releases page <https://github.com/mtniehaus/AutopilotBranding/releases> and download the source ZIP of the latest 4.x release. Extract it to `C:\Software\AutopilotBranding` and unblock the files:

   ```powershell
   Get-ChildItem C:\Software\AutopilotBranding -Recurse | Unblock-File
   ```

2. Read the change history at the end of `README.md`. Note the version you use – your package is the reference for questions after the course.

3. Open the builder for a new project. In a command prompt (not Windows Terminal) in the extracted folder run:

   ```text
   ShowBuilder.cmd C:\Software\AutopilotBranding\Project-Lab
   ```

   The project folder gets `AutopilotBranding.json` (your configuration) and `Assets\` (copies of the sample files, which you can replace).

4. Every task is a cmdlet that you switch on or off and give parameters. Configure at least these tasks:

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

5. Leave these tasks **disabled** and write down why:

   | Task | Why it stays off in this lab |
   |---|---|
   | `Rename-ABComputer` | The deployment profile already names the device (Lab 4.2). Two naming mechanisms fight each other. |
   | `Set-ABEnterpriseEdition` | Edition upgrades belong to licensing (subscription activation), not to branding. |
   | `Remove-ABInstalledPrograms`, `Remove-ABOffice` | Removing programs needs a tested list per hardware model. `Remove-ABInstalledPrograms` is disabled by default for that reason. |
   | `Install-ABWinGetPackages`, `Update-ABEdge`, `Update-ABApps` | Downloads in the ESP cost minutes. Try one in Part D if time permits. |

6. Save the project, close the builder and build the Win32 package headless:

   ```text
   makeapp.cmd C:\Software\AutopilotBranding\Project-Lab
   ```

   The first build installs the packaging module `SvRooij.ContentPrep.Cmdlet` for your user. The result is `AutopilotBranding.intunewin` in the project folder. <!-- VERIFY: output path of makeapp.cmd with a project argument in the current 4.0.x release -->

## Part B – Deliver it in the ESP

7. Intune admin center → **Apps** → **Windows** → **Add** → **Windows app (Win32)**. Upload `AutopilotBranding.intunewin`.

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

8. Take the language pack out, so the redeployment runs faster:

   - Apps → Windows → **German (Austria) language and region** → **Properties** → **Assignments** → Edit → remove the **Required** assignment to `Autopilot-Austria`.
   - Open `ESP-Austria` from Lab 4.2 → **Properties** → **Settings** → **Block device use until required apps are installed** → **Selected** → remove **German (Austria) language and region**, add `Autopilot Branding`.

9. Check the assignment of the app: required for `Autopilot-Austria`. Check in Entra ID that CL5 is still a member of that group (Lab 4.2). Device install status stays empty until CL5 enrolls again.

## Part C – Redeploy CL5

10. Intune admin center → Devices → Windows → `AT-xxxxx` (CL5) → **Wipe** → **Reset device and remove all data** → confirm. CL5 restarts, resets Windows and comes back to OOBE in English (US) after 15 to 30 minutes – the language pack is gone with the reset. Deploy as User2 as in Lab 4.2. A wipe needs Windows RE: if nothing happens, check `reagentc /info` on CL5 (Lab 9.1).
11. During the **Device setup** phase of the ESP, expand **Apps** – `Autopilot Branding` is listed and blocks until it's done.
12. After sign-in, compare with your notes from Lab 4.2: wallpaper, Start alignment, search icon, missing Widgets button, no Edge desktop icon, **Settings** → **System** → **About** support info, time zone.
13. Read the log. The script runs in system context during OOBE, and the log tells you which task did what:

    ```powershell
    Get-Content "$env:ProgramData\Microsoft\AutopilotBranding\AutopilotBranding.log" -Tail 60
    ```

14. Think about the assignment: the runner script makes no changes when OOBE has already completed, unless you start it with `-Force`. What does that mean for an existing device that receives the app later?

## Part D – Optional, if time permits

15. Open the web builder <https://mtniehaus.github.io/AutopilotBranding/> and load your `AutopilotBranding.json`. It runs in the browser; files aren't uploaded.
16. Enable `Install-ABWinGetPackages` with one small package (for example `7zip.7zip`), rebuild, upload the new `.intunewin` to the same app and wipe CL5 again. Measure how much longer the device phase takes.

### Checkpoint

- [ ] `AutopilotBranding.intunewin` built from your own project
- [ ] Autopilot Branding listed as blocking app in the device phase of the ESP
- [ ] At least five customizations visible on CL5 after the redeploy, still in German (Austria)
- [ ] `AutopilotBranding.log` read, and you can name the task behind each change

**Community:** AutopilotBranding is a community project by Michael Niehaus (MIT license), not a Microsoft product. Pin the version you tested and read the change history before you update – the 4.0 release replaced `Config.xml` with the JSON project format (the builder can import an old `Config.xml`).

**Note:** Known issue reported by the author: installing .NET 3.5 fails on Windows 11 24H2 with `0x80070020`, so the default configuration doesn't install it. If a deployment times out in the ESP, the last task that started in the log is your suspect.

**Why a blocking app:** If the branding isn't in the ESP's blocking list, the user may reach the desktop before it ran – and the script quits when it detects that OOBE is over.
