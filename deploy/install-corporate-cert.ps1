#Requires -Version 5.1
<#
.SYNOPSIS
    Installs a corporate CA certificate into the Windows trusted root store.

.DESCRIPTION
    Office Add-ins require HTTPS. In on-premises environments, the internal
    IIS server typically uses a certificate issued by the corporate CA. This
    script installs that CA's root certificate into the LocalMachine\Root
    store so that all domain-joined machines trust the add-in's HTTPS URLs.

    CERTIFICATE STORE
    -----------------
    Target: LocalMachine\Root (Trusted Root Certification Authorities)
    Scope:  All users on the machine
    Privilege required: Administrator

    This script also verifies the installation by querying the store after
    import and printing the certificate thumbprint.

.PARAMETER CertPath
    Path to the corporate CA certificate file (.crt, .cer, or .pem).

.PARAMETER StoreLocation
    Certificate store location. Default is "LocalMachine".
    Use "CurrentUser" for a per-user install (no admin required).

.PARAMETER VerifyOnly
    When present, only checks whether the certificate is already installed.
    Does not modify the certificate store.

.EXAMPLE
    .\install-corporate-cert.ps1 -CertPath "C:\certs\Contoso-CA.crt"

.EXAMPLE
    .\install-corporate-cert.ps1 -CertPath "\\fileserver\certs\Contoso-CA.crt" -VerifyOnly

.EXAMPLE
    .\install-corporate-cert.ps1 -CertPath "C:\certs\corp-ca.pem" -StoreLocation CurrentUser
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory = $true, HelpMessage = "Path to the .crt / .cer / .pem file")]
    [ValidateScript({ Test-Path $_ })]
    [string]$CertPath,

    [ValidateSet("LocalMachine", "CurrentUser")]
    [string]$StoreLocation = "LocalMachine",

    [switch]$VerifyOnly
)

$ErrorActionPreference = "Stop"

# ---------------------------------------------------------------------------
# Validate admin rights for LocalMachine
# ---------------------------------------------------------------------------
if ($StoreLocation -eq "LocalMachine") {
    $currentPrincipal = New-Object Security.Principal.WindowsPrincipal(
        [Security.Principal.WindowsIdentity]::GetCurrent()
    )
    if (-not $currentPrincipal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
        Write-Error "Installing to LocalMachine\Root requires Administrator privileges. Use -StoreLocation CurrentUser or run as Administrator."
    }
}

# ---------------------------------------------------------------------------
# Load certificate
# ---------------------------------------------------------------------------
try {
    $cert = New-Object System.Security.Cryptography.X509Certificates.X509Certificate2($CertPath)
} catch {
    Write-Error "Failed to load certificate from '$CertPath': $_"
}

Write-Host "Certificate loaded:" -ForegroundColor Cyan
Write-Host "  Subject:    $($cert.Subject)"
Write-Host "  Thumbprint: $($cert.Thumbprint)"
Write-Host "  Valid from: $($cert.NotBefore)"
Write-Host "  Valid to:   $($cert.NotAfter)"
Write-Host "  Store:      $StoreLocation\Root"

# ---------------------------------------------------------------------------
# Check if already installed
# ---------------------------------------------------------------------------
$store = New-Object System.Security.Cryptography.X509Certificates.X509Store(
    "Root", [System.Security.Cryptography.X509Certificates.StoreLocation]::$StoreLocation
)
$store.Open("ReadOnly")
$existing = $store.Certificates.Find("FindByThumbprint", $cert.Thumbprint, $false)
$store.Close()

if ($existing.Count -gt 0) {
    Write-Host "`nCertificate is already installed in $StoreLocation\Root." -ForegroundColor Green
    if ($VerifyOnly) { exit 0 }
    Write-Host "Re-importing (overwrite)..." -ForegroundColor Yellow
}

if ($VerifyOnly) {
    Write-Warning "Certificate NOT found in $StoreLocation\Root."
    exit 1
}

# ---------------------------------------------------------------------------
# Install certificate
# ---------------------------------------------------------------------------
try {
    $store = New-Object System.Security.Cryptography.X509Certificates.X509Store(
        "Root", [System.Security.Cryptography.X509Certificates.StoreLocation]::$StoreLocation
    )
    $store.Open("ReadWrite")
    $store.Add($cert)
    $store.Close()

    Write-Host "`nSUCCESS: Certificate installed into $StoreLocation\Root." -ForegroundColor Green

    # Verify
    $store = New-Object System.Security.Cryptography.X509Certificates.X509Store(
        "Root", [System.Security.Cryptography.X509Certificates.StoreLocation]::$StoreLocation
    )
    $store.Open("ReadOnly")
    $verify = $store.Certificates.Find("FindByThumbprint", $cert.Thumbprint, $false)
    $store.Close()

    if ($verify.Count -gt 0) {
        Write-Host "  Verification: Certificate confirmed in store." -ForegroundColor Green
    } else {
        Write-Warning "Verification failed — certificate not found after import."
    }

} catch {
    Write-Error "Failed to install certificate: $_"
}
