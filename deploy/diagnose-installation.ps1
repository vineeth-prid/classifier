#Requires -Version 5.1
<#
.SYNOPSIS
    Diagnoses the OilGas Document Classifier add-in installation environment.

.DESCRIPTION
    This is the FIRST script IT should run when an add-in installation fails.
    It performs a comprehensive health check of the client machine and produces
    a plain-text report that can be copied into a support ticket.

    CHECKS PERFORMED
    ----------------
    1. Office Installation
       - Office version (16.0 = 2016+/M365, 15.0 = 2013)
       - Word and PowerPoint install paths
       - Click-to-Run vs MSI installation type

    2. Certificates
       - Whether the dev self-signed cert is in Trusted Root (dev environments)
       - Whether any corporate CA certs are present

    3. Trusted Catalogs
       - Per-user (HKCU) catalog registrations
       - Machine-wide (HKLM) catalog registrations

    4. Network Reachability
       - Tries to fetch manifest.xml from each registered catalog URL
       - Checks if the add-in content URL (taskpane.html) is reachable

    5. WebView2 Runtime
       - Installed version (required for modern add-in runtime)
       - Minimum required: 91.0.864.41 (May 2021)

    6. Loopback Exemptions
       - Whether localhost loopback exemptions exist for WebView2
       - Required for local dev server sideloading

    OUTPUT
    ------
    - Console: color-coded summary
    - File:    diagnose-report.txt in the current directory

.PARAMETER CatalogUrl
    Optional catalog URL to test reachability against. If omitted, the script
    reads the URL from the registry.

.PARAMETER Quiet
    Suppress console output (report file is still written).

.EXAMPLE
    .\diagnose-installation.ps1

.EXAMPLE
    .\diagnose-installation.ps1 -CatalogUrl "https://classifier.internal.contoso.com"

.EXAMPLE
    .\diagnose-installation.ps1 -Quiet
#>
[CmdletBinding()]
param(
    [string]$CatalogUrl = "",
    [switch]$Quiet
)

$ErrorActionPreference = "Continue"

# ---------------------------------------------------------------------------
# Helper functions
# ---------------------------------------------------------------------------
function Write-CheckHeader($text) {
    if (-not $Quiet) {
        Write-Host "`n========================================" -ForegroundColor Cyan
        Write-Host $text -ForegroundColor Cyan
        Write-Host "========================================" -ForegroundColor Cyan
    }
}

function Write-Result($label, $status, $detail = "", $color = "White") {
    if (-not $Quiet) {
        $icon = switch ($status) {
            "PASS"  { "[PASS]" ; $c = "Green" }
            "FAIL"  { "[FAIL]" ; $c = "Red" }
            "WARN"  { "[WARN]" ; $c = "Yellow" }
            "INFO"  { "[INFO]" ; $c = "Cyan" }
            default { "[$status]"; $c = $color }
        }
        Write-Host "  $icon $label" -ForegroundColor $c -NoNewline
        if ($detail) { Write-Host " — $detail" -ForegroundColor Gray }
        else { Write-Host "" }
    }
}

# Report buffer
$report = @()
$report += "OilGas Document Classifier — Installation Diagnostic Report"
$report += "Generated: $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')"
$report += "Machine:   $env:COMPUTERNAME"
$report += "User:      $env:USERDOMAIN\$env:USERNAME"
$report += "========================================"

# ---------------------------------------------------------------------------
# 1. Office Installation
# ---------------------------------------------------------------------------
Write-CheckHeader "1. Office Installation"

$officeVersion = ""
$wordPath = ""
$pptPath = ""
$installType = "Unknown"

# Try Click-to-Run registry
$c2rKey = "HKLM:\SOFTWARE\Microsoft\Office\ClickToRun\Configuration"
if (Test-Path $c2rKey) {
    $installType = "Click-to-Run"
    $c2rVersion = (Get-ItemProperty -Path $c2rKey -Name "VersionToReport" -ErrorAction SilentlyContinue).VersionToReport
    if ($c2rVersion) {
        $officeVersion = $c2rVersion
        Write-Result "Office Version (C2R)" "INFO" $c2rVersion
        $report += "`n[1] Office Installation"
        $report += "  Install type: Click-to-Run"
        $report += "  Version:      $c2rVersion"
    }
} else {
    # Try MSI registry
    $msiKey = "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall"
    $officeProducts = Get-ChildItem $msiKey -ErrorAction SilentlyContinue | ForEach-Object {
        $p = Get-ItemProperty $_.PSPath -ErrorAction SilentlyContinue
        if ($p.DisplayName -match "Microsoft Office") { $p }
    } | Select-Object -First 1
    if ($officeProducts) {
        $installType = "MSI"
        $officeVersion = $officeProducts.DisplayVersion
        Write-Result "Office Version (MSI)" "INFO" $officeVersion
        $report += "`n[1] Office Installation"
        $report += "  Install type: MSI"
        $report += "  Version:      $officeVersion"
    }
}

if (-not $officeVersion) {
    Write-Result "Office Version" "FAIL" "Office not detected"
    $report += "`n[1] Office Installation"
    $report += "  Status: NOT DETECTED"
}

# Word / PowerPoint paths
$wordPaths = @(
    "${env:ProgramFiles}\Microsoft Office\root\Office16\WINWORD.EXE",
    "${env:ProgramFiles}\Microsoft Office\Office16\WINWORD.EXE",
    "${env:ProgramFiles(x86)}\Microsoft Office\root\Office16\WINWORD.EXE",
    "${env:ProgramFiles(x86)}\Microsoft Office\Office16\WINWORD.EXE"
)
$pptPaths = @(
    "${env:ProgramFiles}\Microsoft Office\root\Office16\POWERPNT.EXE",
    "${env:ProgramFiles}\Microsoft Office\Office16\POWERPNT.EXE",
    "${env:ProgramFiles(x86)}\Microsoft Office\root\Office16\POWERPNT.EXE",
    "${env:ProgramFiles(x86)}\Microsoft Office\Office16\POWERPNT.EXE"
)

$wordFound = $wordPaths | Where-Object { Test-Path $_ } | Select-Object -First 1
$pptFound = $pptPaths | Where-Object { Test-Path $_ } | Select-Object -First 1

if ($wordFound) {
    Write-Result "Word" "PASS" $wordFound
    $report += "  Word:         $wordFound"
} else {
    Write-Result "Word" "FAIL" "Not found"
    $report += "  Word:         NOT FOUND"
}

if ($pptFound) {
    Write-Result "PowerPoint" "PASS" $pptFound
    $report += "  PowerPoint:   $pptFound"
} else {
    Write-Result "PowerPoint" "FAIL" "Not found"
    $report += "  PowerPoint:   NOT FOUND"
}

# ---------------------------------------------------------------------------
# 2. Certificates
# ---------------------------------------------------------------------------
Write-CheckHeader "2. Certificates"
$report += "`n[2] Certificates"

# Check for dev certs (localhost)
$devCertFound = $false
try {
    $store = New-Object System.Security.Cryptography.X509Certificates.X509Store(
        "Root", "LocalMachine"
    )
    $store.Open("ReadOnly")
    $devCerts = $store.Certificates | Where-Object {
        $_.Subject -like "*localhost*" -or $_.Subject -like "*CN=localhost*"
    }
    $store.Close()

    if ($devCerts.Count -gt 0) {
        $devCertFound = $true
        Write-Result "Dev cert (localhost)" "INFO" "$($devCerts.Count) found"
        $report += "  Dev certs:    $($devCerts.Count) found"
        foreach ($c in $devCerts) {
            $report += "    - $($c.Subject) (expires $($c.NotAfter.ToString('yyyy-MM-dd')))"
        }
    } else {
        Write-Result "Dev cert (localhost)" "INFO" "None found"
        $report += "  Dev certs:    None found"
    }
} catch {
    Write-Result "Dev cert check" "WARN" $_
    $report += "  Dev certs:    Check failed — $_"
}

# Check for corporate CA certs
$corpCertCount = 0
try {
    $store = New-Object System.Security.Cryptography.X509Certificates.X509Store(
        "Root", "LocalMachine"
    )
    $store.Open("ReadOnly")
    $corpCerts = $store.Certificates | Where-Object {
        $_.Subject -match "CA|Authority|Certification" -and
        $_.Subject -notmatch "Microsoft|DigiCert|GlobalSign|Baltimore|VeriSign|Entrust|Go Daddy|Starfield|Thawte|GeoTrust|COMODO|USERTrust|AddTrust|DST|GTE"
    }
    $corpCertCount = $corpCerts.Count
    $store.Close()

    if ($corpCertCount -gt 0) {
        Write-Result "Corporate CA certs" "INFO" "$corpCertCount found"
        $report += "  Corporate CA: $corpCertCount found"
    } else {
        Write-Result "Corporate CA certs" "WARN" "None found"
        $report += "  Corporate CA: None found (may cause trust issues on-prem)"
    }
} catch {
    Write-Result "Corporate CA check" "WARN" $_
    $report += "  Corporate CA: Check failed — $_"
}

# ---------------------------------------------------------------------------
# 3. Trusted Catalogs
# ---------------------------------------------------------------------------
Write-CheckHeader "3. Trusted Catalogs"
$report += "`n[3] Trusted Catalogs"

$hkcuCatalog = $null
$hklmCatalog = $null

$hkcuPath = "HKCU:\Software\Policies\Microsoft\Office\16.0\WEF\TrustedCatalogs"
$hklmPath = "HKLM:\Software\Policies\Microsoft\Office\16.0\WEF\TrustedCatalogs"

if (Test-Path $hkcuPath) {
    $props = Get-ItemProperty -Path $hkcuPath -ErrorAction SilentlyContinue
    if ($props.CatalogUrl) {
        $hkcuCatalog = $props.CatalogUrl
        Write-Result "HKCU catalog" "INFO" $hkcuCatalog
        $report += "  HKCU:         $hkcuCatalog"
        $report += "  ShowInMenu:   $($props.ShowInMenu)"
    } else {
        Write-Result "HKCU catalog" "INFO" "Key exists but no CatalogUrl"
        $report += "  HKCU:         Key exists but no CatalogUrl"
    }
} else {
    Write-Result "HKCU catalog" "INFO" "Not registered"
    $report += "  HKCU:         Not registered"
}

if (Test-Path $hklmPath) {
    $props = Get-ItemProperty -Path $hklmPath -ErrorAction SilentlyContinue
    if ($props.CatalogUrl) {
        $hklmCatalog = $props.CatalogUrl
        Write-Result "HKLM catalog" "INFO" $hklmCatalog
        $report += "  HKLM:         $hklmCatalog"
        $report += "  ShowInMenu:   $($props.ShowInMenu)"
    } else {
        Write-Result "HKLM catalog" "INFO" "Key exists but no CatalogUrl"
        $report += "  HKLM:         Key exists but no CatalogUrl"
    }
} else {
    Write-Result "HKLM catalog" "INFO" "Not registered"
    $report += "  HKLM:         Not registered"
}

if (-not $hkcuCatalog -and -not $hklmCatalog) {
    Write-Result "Catalog Registration" "FAIL" "No trusted catalogs found"
    $report += "  STATUS:       NO CATALOGS REGISTERED"
}

# Use explicit CatalogUrl param or fall back to registry
$testUrl = $CatalogUrl
if (-not $testUrl) { $testUrl = $hkcuCatalog }
if (-not $testUrl) { $testUrl = $hklmCatalog }

# ---------------------------------------------------------------------------
# 4. Network Reachability
# ---------------------------------------------------------------------------
Write-CheckHeader "4. Network Reachability"
$report += "`n[4] Network Reachability"

if ($testUrl) {
    # For file shares, skip HTTP test
    if ($testUrl -match "^\\\\") {
        Write-Result "Catalog URL" "INFO" "UNC path — skipping HTTP test"
        $report += "  Catalog URL:  $testUrl (UNC — HTTP test skipped)"

        # Test UNC path accessibility
        try {
            $items = Get-ChildItem $testUrl -ErrorAction Stop | Select-Object -First 3
            Write-Result "UNC accessibility" "PASS" "$($items.Count) items visible"
            $report += "  UNC access:   PASS — $($items.Count) items visible"
        } catch {
            Write-Result "UNC accessibility" "FAIL" $_
            $report += "  UNC access:   FAIL — $_"
        }
    } else {
        $report += "  Catalog URL:  $testUrl"

        # Test manifest reachability
        try {
            $response = Invoke-WebRequest -Uri "$testUrl/manifest.xml" -Method HEAD `
                -TimeoutSec 10 -UseBasicParsing -ErrorAction Stop
            Write-Result "Manifest URL" "PASS" "HTTP $($response.StatusCode)"
            $report += "  Manifest:     PASS — HTTP $($response.StatusCode)"
        } catch {
            Write-Result "Manifest URL" "FAIL" $_
            $report += "  Manifest:     FAIL — $_"
        }

        # Test taskpane reachability
        try {
            $response = Invoke-WebRequest -Uri "$testUrl/taskpane.html" -Method HEAD `
                -TimeoutSec 10 -UseBasicParsing -ErrorAction Stop
            Write-Result "Taskpane URL" "PASS" "HTTP $($response.StatusCode)"
            $report += "  Taskpane:     PASS — HTTP $($response.StatusCode)"
        } catch {
            Write-Result "Taskpane URL" "FAIL" $_
            $report += "  Taskpane:     FAIL — $_"
        }

        # Test Office.js reachability (for cloud builds)
        try {
            $cdnUrl = "https://appsforoffice.microsoft.com/lib/1.1/hosted/office.js"
            $response = Invoke-WebRequest -Uri $cdnUrl -Method HEAD `
                -TimeoutSec 10 -UseBasicParsing -ErrorAction Stop
            Write-Result "Office.js CDN" "PASS" "HTTP $($response.StatusCode)"
            $report += "  Office.js CDN: PASS — HTTP $($response.StatusCode)"
        } catch {
            Write-Result "Office.js CDN" "WARN" "Not reachable (expected for air-gapped)"
            $report += "  Office.js CDN: WARN — Not reachable (expected for air-gapped)"
        }
    }
} else {
    Write-Result "Network test" "SKIP" "No catalog URL to test"
    $report += "  Test skipped: No catalog URL available"
}

# ---------------------------------------------------------------------------
# 5. WebView2 Runtime
# ---------------------------------------------------------------------------
Write-CheckHeader "5. WebView2 Runtime"
$report += "`n[5] WebView2 Runtime"

$wv2Key = "HKLM:\SOFTWARE\WOW6432Node\Microsoft\EdgeUpdate\Clients\{F3017226-FE2A-4295-8BDF-00C3A9A7E4C5}"
$wv2Version = ""

if (Test-Path $wv2Key) {
    $wv2Props = Get-ItemProperty -Path $wv2Key -ErrorAction SilentlyContinue
    $wv2Version = $wv2Props.pv
    if ($wv2Version) {
        # Minimum required: 91.0.864.41 (May 2021)
        $minVersion = [version]"91.0.864.41"
        $currentVersion = [version]($wv2Version -replace "^(\d+\.\d+\.\d+).*", '$1')
        if ($currentVersion -ge $minVersion) {
            Write-Result "WebView2" "PASS" "Version $wv2Version"
            $report += "  WebView2:     PASS — Version $wv2Version"
        } else {
            Write-Result "WebView2" "WARN" "Version $wv2Version (minimum: 91.0.864.41)"
            $report += "  WebView2:     WARN — Version $wv2Version (minimum: 91.0.864.41)"
        }
    } else {
        Write-Result "WebView2" "FAIL" "Installed but version not found"
        $report += "  WebView2:     FAIL — Installed but version not found"
    }
} else {
    Write-Result "WebView2" "FAIL" "Not installed"
    $report += "  WebView2:     FAIL — Not installed"
    $report += "  Download:     https://go.microsoft.com/fwlink/p/?LinkId=2124703"
}

# ---------------------------------------------------------------------------
# 6. Loopback Exemptions (dev environments)
# ---------------------------------------------------------------------------
Write-CheckHeader "6. Loopback Exemptions"
$report += "`n[6] Loopback Exemptions"

try {
    $loopbackOutput = netsh interface ipv4 show excludedportrange protocol=tcp 2>&1
    # More relevant: check for localhost exemptions used by add-ins
    $loopback = CheckNetIsolation LoopbackExempt -s 2>&1 | Out-String

    if ($loopback -match "microsoft.win32webviewhost_cw5n1h2txyewy" -or
        $loopback -match "microsoft.windows.softwaredatapurger") {
        Write-Result "Loopback exemptions" "INFO" " exemptions present"
        $report += "  Loopback:     Exemptions present"
    } else {
        Write-Result "Loopback exemptions" "INFO" "No exemptions (normal for production)"
        $report += "  Loopback:     No exemptions (normal for production)"
    }
} catch {
    Write-Result "Loopback check" "INFO" "Could not query (non-critical)"
    $report += "  Loopback:     Could not query (non-critical)"
}

# ---------------------------------------------------------------------------
# Summary
# ---------------------------------------------------------------------------
$report += "`n========================================"
$report += "END OF REPORT"
$report += "========================================"

$reportPath = Join-Path $PWD "diagnose-report.txt"
$report -join "`r`n" | Out-File -FilePath $reportPath -Encoding utf8 -Force

if (-not $Quiet) {
    Write-Host "`n========================================" -ForegroundColor Green
    Write-Host "DIAGNOSTIC COMPLETE" -ForegroundColor Green
    Write-Host "========================================" -ForegroundColor Green
    Write-Host "Report written to: $reportPath" -ForegroundColor Cyan
    Write-Host "`nNext steps:" -ForegroundColor Yellow
    Write-Host "  - If any checks show [FAIL], review the report above."
    Write-Host "  - For certificate issues, run install-corporate-cert.ps1."
    Write-Host "  - For catalog issues, run install-trusted-catalog.ps1."
    Write-Host "  - Attach diagnose-report.txt to your support ticket."
}
