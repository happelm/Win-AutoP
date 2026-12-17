# Platform script for the device preparation policy (Win-AutoP Lab 5.1).
# Runs in OOBE as SYSTEM (Allowed Scripts in the policy, assigned to DP-Devices).
# 1. Writes a marker file with a timestamp - proves the script ran before the first sign-in.
# 2. Sets AutoAcceptSsoPermission = 1 so Windows in the EEA doesn't ask the user to allow
#    single sign-on when the Company Portal opens (Learn: Admin control for SSO prompts in Windows,
#    needs KB5101650 or later on 24H2/25H2). Learn's text and screenshot show different paths -> both are written.
New-Item -Path "$env:ProgramData\Smart" -ItemType Directory -Force | Out-Null
"Device preparation ran at $(Get-Date -Format s)" | Set-Content -Path "$env:ProgramData\Smart\DevicePrep.txt"
foreach ($key in 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\AAD', 'HKLM:\SOFTWARE\Policies\Microsoft\AAD') {
    New-Item -Path $key -Force | Out-Null
    New-ItemProperty -Path $key -Name AutoAcceptSsoPermission -PropertyType DWord -Value 1 -Force | Out-Null
}
