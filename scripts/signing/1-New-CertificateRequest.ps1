<#
.SYNOPSIS
  Step 1: creates a Certificate Signing Request (CSR) for an Apple Distribution
  certificate, using Windows' built-in certreq (no Mac or OpenSSL needed).

.DESCRIPTION
  The private key stays in your Windows user certificate store. Upload the .csr
  to developer.apple.com (Certificates > + > Apple Distribution), download the
  .cer it gives you, then run 2-Export-P12.ps1.

.EXAMPLE
  .\1-New-CertificateRequest.ps1 -Email you@example.com
#>
param(
    [Parameter(Mandatory)] [string] $Email,
    [string] $CommonName = "Widget Studio Distribution",
    [string] $OutDir = (Join-Path $PSScriptRoot "out")
)

$ErrorActionPreference = "Stop"
New-Item -ItemType Directory -Force $OutDir | Out-Null

$inf = Join-Path $OutDir "request.inf"
$csr = Join-Path $OutDir "WidgetStudio.csr"

@"
[Version]
Signature = "`$Windows NT`$"

[NewRequest]
Subject = "CN=$CommonName, E=$Email, C=US"
KeyAlgorithm = RSA
KeyLength = 2048
HashAlgorithm = sha256
Exportable = TRUE
MachineKeySet = FALSE
KeySpec = 1
KeyUsage = 0xa0
RequestType = PKCS10
ProviderName = "Microsoft Enhanced RSA and AES Cryptographic Provider"
"@ | Set-Content -Path $inf -Encoding ascii

if (Test-Path $csr) { Remove-Item $csr }
certreq.exe -new -user -q $inf $csr | Out-Null
if (-not (Test-Path $csr)) { throw "certreq did not create the CSR." }

Write-Host ""
Write-Host "Created: $csr" -ForegroundColor Green
Write-Host ""
Write-Host "Next:"
Write-Host "  1. Go to https://developer.apple.com/account/resources/certificates/add"
Write-Host "  2. Choose 'Apple Distribution', upload the .csr above, and download the .cer."
Write-Host "  3. Run: .\2-Export-P12.ps1 -CerPath <path to distribution.cer>"
