<#
.SYNOPSIS
  Step 3: copies a provisioning profile as base64 for a GitHub secret.

.EXAMPLE
  .\3-Profile-ToBase64.ps1 -Path "$HOME\Downloads\WidgetStudio_AdHoc.mobileprovision"
  # paste into APP_PROFILE_BASE64 (app) or WIDGET_PROFILE_BASE64 (widgets)
#>
param([Parameter(Mandatory)] [string] $Path)

$ErrorActionPreference = "Stop"
$bytes = [IO.File]::ReadAllBytes((Resolve-Path $Path).Path)

# Show which bundle ID the profile is for, so it goes into the right secret.
$text = [Text.Encoding]::ASCII.GetString($bytes)
$match = [regex]::Match($text, "<key>application-identifier</key>\s*<string>[A-Z0-9]+\.([^<]+)</string>")
$bundle = if ($match.Success) { $match.Groups[1].Value } else { "unknown" }

Set-Clipboard -Value ([Convert]::ToBase64String($bytes))
Write-Host "Profile for bundle ID: $bundle" -ForegroundColor Green
switch ($bundle) {
    "com.widgetstudio.app"         { Write-Host "Base64 copied. Paste it into the secret APP_PROFILE_BASE64." }
    "com.widgetstudio.app.widgets" { Write-Host "Base64 copied. Paste it into the secret WIDGET_PROFILE_BASE64." }
    default                        { Write-Host "Base64 copied, but this bundle ID isn't one the project uses." -ForegroundColor Yellow }
}
