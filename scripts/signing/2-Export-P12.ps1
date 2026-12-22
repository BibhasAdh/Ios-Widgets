<#
.SYNOPSIS
  Step 2: joins the .cer from Apple with the private key made in step 1,
  exports a password-protected .p12, and copies its base64 for GitHub.

.EXAMPLE
  .\2-Export-P12.ps1 -CerPath "$HOME\Downloads\distribution.cer"
#>
param(
    [Parameter(Mandatory)] [string] $CerPath,
    [string] $OutDir = (Join-Path $PSScriptRoot "out")
)

$ErrorActionPreference = "Stop"
New-Item -ItemType Directory -Force $OutDir | Out-Null
$CerPath = (Resolve-Path $CerPath).Path

$cer = New-Object System.Security.Cryptography.X509Certificates.X509Certificate2 $CerPath
$thumb = $cer.Thumbprint
Write-Host "Certificate: $($cer.Subject)"

# Install the certificate and pair it with the pending private key.
certreq.exe -accept -user -q $CerPath 2>$null | Out-Null
$installed = Get-Item "Cert:\CurrentUser\My\$thumb" -ErrorAction SilentlyContinue
if (-not $installed -or -not $installed.HasPrivateKey) {
    # Fallback: import, then let certutil find the matching key.
    Import-Certificate -FilePath $CerPath -CertStoreLocation Cert:\CurrentUser\My | Out-Null
    certutil.exe -user -repairstore my $thumb | Out-Null
    $installed = Get-Item "Cert:\CurrentUser\My\$thumb" -ErrorAction SilentlyContinue
}
if (-not $installed -or -not $installed.HasPrivateKey) {
    throw "Couldn't find the private key for this certificate. Was the .csr made on this PC with 1-New-CertificateRequest.ps1?"
}

$password = Read-Host "Choose a password for the .p12 (you'll save it as the P12_PASSWORD secret)" -AsSecureString
$p12 = Join-Path $OutDir "WidgetStudio-distribution.p12"
# TripleDES keeps the file importable by macOS's `security` tool on CI.
Export-PfxCertificate -Cert $installed -FilePath $p12 -Password $password -CryptoAlgorithmOption TripleDES_SHA1 | Out-Null

$b64 = [Convert]::ToBase64String([IO.File]::ReadAllBytes($p12))
Set-Content -Path "$p12.base64.txt" -Value $b64 -Encoding ascii -NoNewline
Set-Clipboard -Value $b64

Write-Host ""
Write-Host "Exported: $p12" -ForegroundColor Green
Write-Host "Its base64 is on your clipboard (also saved to $p12.base64.txt)."
Write-Host "Paste it into a GitHub secret named BUILD_CERTIFICATE_BASE64."
Write-Host ""
Write-Host "For each provisioning profile, run:"
Write-Host "  .\3-Profile-ToBase64.ps1 -Path <file>.mobileprovision"
