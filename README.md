# windows11-debloat-script
Reusable PowerShell script for debloating Windows 11 by removing OEM utilities, Xbox components, and preinstalled consumer apps while disabling Windows features that reinstall them.

The goal is not to strip Windows down to the bones, but to remove the obvious extras while leaving the core system components intact and stable.

What the script removes

The script targets a mix of OEM utilities, promotional apps, and Microsoft consumer apps that often appear on new systems.

Examples include:

McAfee security trial

HP JumpStarts

HP Privacy Settings

HP Support Assistant

WildTangent games

Amazon / Booking promotional apps

Microsoft Solitaire

Skype

Clipchamp

Bing News / Bing Weather

Xbox apps and gaming services (where removable)

several other consumer-oriented Microsoft apps

The script also removes these apps from the Windows provisioning list, which means new user profiles will not automatically reinstall them.

What it does besides uninstall apps

In addition to removing software, the script also:

disables the Windows consumer experience setting that can reinstall suggested apps

removes some OEM Win32 software

logs actions to a file so you can see what was removed or skipped

What it intentionally does NOT remove

Some packages might look unnecessary but are actually part of Windows infrastructure. Removing them can break things like the Start menu, Settings app, or the Microsoft Store.

The script intentionally leaves alone components such as:

Windows Store

Desktop App Installer

Edge WebView2 runtime

Visual C++ runtimes

.NET runtimes

Windows shell host components

security and account infrastructure

Certain Xbox components (for example Microsoft.XboxGameCallableUI) are protected by Windows and cannot be removed through normal AppX commands.

Requirements

Windows 11

PowerShell (64-bit)

Administrator privileges

How to run the script

Open PowerShell as Administrator.

Allow scripts to run in the current session:

Set-ExecutionPolicy -Scope Process Bypass

Navigate to the folder where the script is located. For example:

cd ~/Downloads

Then run the script:

.\win11-debloat-oem-xbox.ps1
Log file

The script writes a log file to your desktop called:

debloat_log.txt

The log shows:

apps that were removed

apps that were not present

packages Windows refused to remove

After running

It’s a good idea to restart the computer after the script finishes. This ensures background services stop and Windows fully unregisters removed AppX packages.

Notes

Package names can vary slightly between OEM machines, so the script is designed to skip anything it cannot find instead of failing.

Windows feature updates can occasionally reinstall certain consumer apps. The script disables the main mechanism that triggers that behavior, but Windows sometimes changes things between releases.

License

Use it however you want. Modify it, improve it, or adapt it for your own cleanup workflow.
