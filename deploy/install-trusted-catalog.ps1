#Requires -Version 5.1
<#
.SYNOPSIS
    Registers an Office Add-in trusted catalog URL for Word and PowerPoint.

.DESCRIPTION
    This script writes the registry keys required for Office to recognize a
    trusted add-in catalog. Once registered, Word and PowerPoint will query
    the catalog on startup and display any add-ins (including the OilGas
    Document Classifier) in the ribbon.

    The script supports both per-user (HKCU) and machine-wide (HKLM) scopes.
    Machine-wide requires running PowerShell as Administrator.

    REGISTRY KEYS MODIFIED
    ----------------------
    Per-user (default):
      HKCU\Software\Policies\Microsoft\Office\16.0\WEF\TrustedCatalogs
        - CatalogUrl  (REG_SZ)    = The catalog URL
        - ShowInMenu  (REG_DWORD) = 1

    Machine-wide (--AllUsers):
      HKLM\Software\Policies\Microsoft\Office\16.0\WEF\TrustedCatalogs
        - CatalogUrl  (REG_SZ)    = The catalog URL
        - ShowInMenu  (REG_DWORD) = 1

    The "WEF" key stands for Web Extensibility Framework — Office's shared
    add-in runtime. A single registration under WEF covers Word, Excel,
    PowerPoint, and Outlook.

    OFFICE VERSION NOTE
    -------------------
    Office 2016, Office 2019, Office LTSC 2021, and Microsoft 365 Apps all
    use registry version "16.0". If you are on Office 2013, change the
    $OfficeVersion parameter to "15.0".

.PARAMETER CatalogUrl
    The HTTPS URL of the trusted catalog (e.g.
    https://sharepoint.contoso.com/sites/appcatalog).
    For file-share catalogs, use a UNC path:
    \\fileserver\OfficeAddins\

.PARAMETER AllUsers
    When present, writes to HKLM (machine-wide) instead of HKCU.
    Requires Administrator privileges.

.PARAMETER OfficeVersion
    Office registry version. Default is "16.0" (Office 2016+ / M365).
    Use "15.0" for Office 2013.

.EXAMPLE
    .\install-trusted-catalog.ps1 -CatalogUrl "https://sharepoint.contoso.com/sites/appcatalog"

.EXAMPLE
    .\install-trusted-catalog.ps1 -CatalogUrl "\\fileserver\OfficeAddins\" -AllUsers

.EXAMPLE
    .\install-trusted-catalog.ps1 -CatalogUrl "https://intranet.contoso.com/classifier" -OfficeVersion "15.0"
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory = $true, HelpMessage = "HTTPS URL or UNC path of the trusted catalog")]
    [string]$CatalogUrl,

    [switch]$AllUsers,

    [string]$OfficeVersion = "16.0"
)

$ErrorActionPreference = "Stop"

# ---------------------------------------------------------------------------
# Validate inputs
# ---------------------------------------------------------------------------
if ($CatalogUrl -notmatch "^https?://" -and $CatalogUrl -notmatch "^\\\\") {
    Write-Error "CatalogUrl must be an HTTPS URL (https://...) or a UNC path (\\server\share\). Got: $CatalogUrl"
}

# Trim trailing backslash from UNC paths (consistency)
$CatalogUrl = $CatalogUrl.TrimEnd('\')

# ---------------------------------------------------------------------------
# Determine registry scope
# ---------------------------------------------------------------------------
if ($AllUsers) {
    $scope = "Machine"
    $regBase = "HKLM:\Software\Policies\Microsoft\Office\$OfficeVersion\WEF\TrustedCatalogs"

    # Verify elevation
    $currentPrincipal = New-Object Security.Principal.WindowsPrincipal(
        [Security.Principal.WindowsIdentity]::GetCurrent()
    )
    if (-not $currentPrincipal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
        Write-Error "The -AllUsers switch requires Administrator privileges. Re-run PowerShell as Administrator."
    }
} else {
    $scope = "Current User"
    $regBase = "HKCU:\Software\Policies\Microsoft\Office\$OfficeVersion\WEF\TrustedCatalogs"
}

# ---------------------------------------------------------------------------
# Write registry keys
# ---------------------------------------------------------------------------
try {
    Write-Host "Registering trusted catalog for $scope ..." -ForegroundColor Cyan
    Write-Host "  Registry path: $regBase"
    Write-Host "  Catalog URL:   $CatalogUrl"

    # Ensure the key exists
    if (-not (Test-Path $regBase)) {
        New-Item -Path $regBase -Force | Out-Null
        Write-Host "  Created registry key." -ForegroundColor DarkGray
    }

    # Set CatalogUrl
    New-ItemProperty -Path $regBase -Name "CatalogUrl" -Value $CatalogUrl `
        -PropertyType String -Force | Out-Null

    # Set ShowInMenu = 1 (makes add-ins visible in the Insert / Home tab)
    New-ItemProperty -Path $regBase -Name "ShowInMenu" -Value 1 `
        -PropertyType DWord -Force | Out-Null

    Write-Host "`nSUCCESS: Trusted catalog registered." -ForegroundColor Green
    Write-Host "  Scope:        $scope"
    Write-Host "  Office version: $OfficeVersion"
    Write-Host "  Catalog URL:  $CatalogUrl"
    Write-Host "  Show in menu: Enabled"

    Write-Host "`nNEXT STEPS:" -ForegroundColor Yellow
    Write-Host "  1. Restart Word / PowerPoint if already running."
    Write-Host "  2. Look for the 'Classification' group on the Home tab."
    Write-Host "  3. If the group does not appear, run diagnose-installation.ps1."

} catch {
    Write-Error "Failed to register trusted catalog: $_"
    exit 1
}
