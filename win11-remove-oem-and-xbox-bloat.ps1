# # 1. Review installed built-in apps
# Get-AppxPackage | Select-Object Name, PackageFullName

# # 2. Review provisioned apps
# Get-AppxProvisionedPackage -Online | Sort-Object DisplayName | Select-Object DisplayName, PackageName

# # 3. Review desktop apps too
# winget list

# ===============================
# Windows 11 Debloat Script
# ===============================

$ErrorActionPreference = "Continue"

$LogFile = "$env:USERPROFILE\Desktop\debloat_log.txt"

function Log {
    param([string]$msg)
    "$((Get-Date).ToString('s'))  $msg" | Tee-Object -FilePath $LogFile -Append
}

Log "Debloat started"

# --------------------------------
# APPX PACKAGES TO REMOVE
# --------------------------------

$AppxTargets = @(
"26720RandomSaladGamesLLC.SimpleSolitaire",
"5A894077.McAfeeSecurity",
"AD2F1837.HPJumpStarts",
"AD2F1837.HPPrivacySettings",
"AD2F1837.HPSupportAssistant",
"Amazon.com.Amazon",
"Clipchamp.Clipchamp",
"Microsoft.BingNews",
"Microsoft.BingWeather",
"Microsoft.GetHelp",
"Microsoft.Microsoft3DViewer",
"Microsoft.MicrosoftOfficeHub",
"Microsoft.MicrosoftSolitaireCollection",
"Microsoft.MixedReality.Portal",
"Microsoft.People",
"Microsoft.SkypeApp",
"Microsoft.Todos",
"Microsoft.WindowsFeedbackHub",
"Microsoft.WindowsMaps",
"Microsoft.YourPhone",
"Microsoft.ZuneMusic",
"Microsoft.ZuneVideo",
"MSTeams",
"PricelinePartnerNetwork.Booking.comUSABigsavingson",
"WildTangentGames.63435CFB65F55",

# paint + xbox cleanup
"Microsoft.MSPaint",
"Microsoft.XboxApp",
"Microsoft.Xbox.TCUI",
"Microsoft.XboxGamingOverlay",
"Microsoft.XboxIdentityProvider",
"Microsoft.XboxSpeechToTextOverlay",
"Microsoft.GamingApp"
)

foreach ($pkg in $AppxTargets) {

    Log "Checking Appx: $pkg"

    Get-AppxPackage -AllUsers -Name $pkg -ErrorAction SilentlyContinue |
    ForEach-Object {

        try {
            Remove-AppxPackage -Package $_.PackageFullName -AllUsers -ErrorAction Stop
            Log "Removed installed Appx $($_.Name)"
        }
        catch {
            Log "Failed removing installed Appx $($_.Name)"
        }

    }

    Get-AppxProvisionedPackage -Online |
    Where-Object { $_.DisplayName -eq $pkg -or $_.PackageName -like "$pkg*" } |
    ForEach-Object {

        try {
            Remove-AppxProvisionedPackage -Online -PackageName $_.PackageName | Out-Null
            Log "Removed provisioned Appx $($_.DisplayName)"
        }
        catch {
            Log "Failed removing provisioned Appx $($_.DisplayName)"
        }

    }

}

# --------------------------------
# WIN32 PROGRAM REMOVAL
# --------------------------------

$Win32Targets = @(
"WildTangent Games",
"WildTangent Helper",
"WildTangent ShortcutProvider",
"Windows PC Health Check",
"HP Connection Optimizer",
"HP Documentation"
)

$Programs = Get-ItemProperty `
HKLM:\Software\Microsoft\Windows\CurrentVersion\Uninstall\*, `
HKLM:\Software\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*, `
HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\* `
-ErrorAction SilentlyContinue |
Where-Object { $_.DisplayName }

foreach ($target in $Win32Targets) {

    $Programs | Where-Object { $_.DisplayName -eq $target } |
    ForEach-Object {

        $cmd = $_.QuietUninstallString
        if (!$cmd) { $cmd = $_.UninstallString }

        if ($cmd) {

            Log "Running uninstall: $($_.DisplayName)"

            try {
                Start-Process cmd.exe -ArgumentList "/c $cmd" -Wait -WindowStyle Hidden
            }
            catch {
                Log "Failed uninstall: $($_.DisplayName)"
            }

        }

    }

}

# --------------------------------
# DISABLE CONSUMER APP REINSTALL
# --------------------------------

Log "Disabling consumer experience reinstall"

New-Item -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\CloudContent" -Force | Out-Null

Set-ItemProperty `
-Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\CloudContent" `
-Name "DisableWindowsConsumerFeatures" `
-Type DWord `
-Value 1

# --------------------------------
# DISABLE CONTENT DELIVERY ADS
# --------------------------------

New-Item `
-Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager" `
-Force | Out-Null

Set-ItemProperty `
-Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager" `
-Name "SilentInstalledAppsEnabled" `
-Type DWord `
-Value 0

Set-ItemProperty `
-Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager" `
-Name "SystemPaneSuggestionsEnabled" `
-Type DWord `
-Value 0

Log "Debloat complete"
Log "Reboot recommended"