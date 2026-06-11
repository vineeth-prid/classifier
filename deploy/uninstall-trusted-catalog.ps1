#Requires -Version 5.1
<#
.SYNOPSIS
    Removes an Office Add-in trusted catalog registration.

.DESCRIPTION
    Reverses the changes made by install-trusted-catalog.ps1 by removing the
    CatalogUrl and ShowInMenu values from the WEF\TrustedCatalogs registry key.

    If no catalog URL is specified, the script removes ALL trusted catalog
    entries for the selected scope. Use with caution.

    REGISTRY KEYS REMOVED
    ---------------------
    Per-user (default):
      HKCU\Software\Policies\Microsoft\Office\16.0\WEF\TrustedCatalogs
        - CatalogUrl  (REG_SZ)
        - ShowInMenu  (REG_DWORD)

    Machine-wide (--AllUsers):
      HKLM\Software\Policies\Microsoft\Office\16.0\WEF\TrustedCatalogs
        - CatalogUrl  (REG_SZ)
        - ShowInMenu  (REG_DWORD)

.PARAMETER CatalogUrl
    (Optional) The specific catalog URL to remove. If omitted, ALL catalog
    registrations are removed for the selected scope.

.PARAMETER AllUsers
    When present, removes from HKLM (machine-wide) instead of HKCU.
    Requires Administrator privileges.

.PARAMETER OfficeVersion
    Office registry version. Default is "16.0".

.EXAMPLE
    .\uninstall-trusted-catalog.ps1
    # Removes all trusted catalogs for the current user

.EXAMPLE
    .\uninstall-trusted-catalog.ps1 -CatalogUrl "https://sharepoint.contoso.com/sites/appcatalog"

.EXAMPLE
    .\uninstall-trusted-catalog.ps1 -AllUsers
    # Removes all trusted catalogs machine-wide (requires Admin)
#>
[CmdletBinding()]
param(
    [Parameter(HelpMessage = "Specific catalog URL to remove. Omit to remove all.")]
    [string]$CatalogUrl = "",

    [switch]$AllUsers,

    [string]$OfficeVersion = "16.0"
)

$ErrorActionPreference = "Stop"

# ---------------------------------------------------------------------------
# Determine registry scope
# ---------------------------------------------------------------------------
if ($AllUsers) {
    $scope = "Machine"
    $regBase = "HKLM:\Software\Policies\Microsoft\Office\$OfficeVersion\WEF\TrustedCatalogs"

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
# Remove registry entries
# ---------------------------------------------------------------------------
if (-not (Test-Path $regBase)) {
    Write-Host "No trusted catalog registration found for $scope. Nothing to remove." -ForegroundColor Yellow
    exit 0
}

if ($CatalogUrl) {
    # Remove only the matching catalog
    $existing = Get-ItemProperty -Path $regBase -Name "CatalogUrl" -ErrorAction SilentlyContinue
    if ($existing -and $existing.CatalogUrl -eq $CatalogUrl) {
        Remove-ItemProperty -Path $regBase -Name "CatalogUrl" -Force
        Remove-ItemProperty -Path $regBase -Name "ShowInMenu" -Force -ErrorAction SilentlyContinue
        Write-Host "SUCCESS: Removed catalog '$CatalogUrl' from $scope scope." -ForegroundColor Green
    } else {
        Write-Warning "Catalog URL '$CatalogUrl' not found in $scope scope. Existing: $($existing.CatalogUrl)"
    }
} else {
    # Remove ALL catalogs for this scope
    Remove-Item -Path $regBase -Recurse -Force
    Write-Host "SUCCESS: Removed ALL trusted catalog registrations from $scope scope." -ForegroundColor Green
}

Write-Host "`nNOTE: Users must restart Word / PowerPoint for the change to take effect." -ForegroundColor Yellow
