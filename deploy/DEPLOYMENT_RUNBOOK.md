# OilGas Document Classifier — IT Deployment Runbook

This runbook is the single source of truth for deploying the OilGas Document
Classifier add-in in enterprise environments. It covers all deployment scenarios
and provides exact commands you can copy and run.

---

## Table of Contents

1. [Pre-Flight Checklist](#1-pre-flight-checklist)
2. [Choose Your Deployment Scenario](#2-choose-your-deployment-scenario)
3. [Cloud Deployment (Microsoft 365)](#3-cloud-deployment-microsoft-365)
4. [On-Premises SharePoint App Catalog](#4-on-premises-sharepoint-app-catalog)
5. [On-Premises File-Share Catalog](#5-on-premises-file-share-catalog)
6. [Air-Gapped Deployment](#6-air-gapped-deployment)
7. [Diagnose a Failed Installation](#7-diagnose-a-failed-installation)
8. [Common Errors and Fixes](#8-common-errors-and-fixes)
9. [Rollback Procedure](#9-rollback-procedure)
10. [Group Policy Deployment](#10-group-policy-deployment)

---

## 1. Pre-Flight Checklist

Run this checklist on a representative client machine **before** rolling out
to all users.

| # | Check | How to Verify | Must Pass |
|---|-------|-------------|-----------|
| 1 | Office 2016+ or M365 Apps installed | Open Word → File → Account → About | Yes |
| 2 | Word and PowerPoint are installed | Check Start Menu for both apps | Yes |
| 3 | WebView2 runtime installed | Run `diagnose-installation.ps1` | Yes |
| 4 | Corporate CA cert trusted (on-prem only) | `install-corporate-cert.ps1 -VerifyOnly` | Yes (on-prem) |
| 5 | Add-in URL reachable from client | `Invoke-WebRequest -Uri <URL>/taskpane.html` | Yes |
| 6 | User has ReadWriteDocument permission | Any Office user can save files | Yes |
| 7 | Diagnose script runs clean | `.\deploy\diagnose-installation.ps1` | All checks green |

**One-liner pre-flight:**

```powershell
# Download and run the diagnostic script first
.\deploy\diagnose-installation.ps1 -CatalogUrl "https://your-host/taskpane.html"
# Review the output. Fix any [FAIL] items before proceeding.
```

---

## 2. Choose Your Deployment Scenario

| Scenario | Catalog Type | Asset Host | Internet Required | Best For |
|----------|-------------|------------|-------------------|----------|
| **Cloud** | M365 Integrated Apps | Public HTTPS server | Yes | M365 tenants with internet |
| **On-Prem SharePoint** | SharePoint App Catalog | Internal IIS | No | Enterprises with SharePoint Server |
| **On-Prem File Share** | UNC file share | Internal IIS | No | Simplest on-prem (no SharePoint) |
| **Air-Gapped** | SharePoint or File Share | Internal IIS | No | Networks with no external connectivity |

> **Decision tree:**
> - Do your users have internet access and M365? → **Cloud**
> - Do you have SharePoint Server? → **On-Prem SharePoint**
> - No SharePoint, just need it to work? → **On-Prem File Share**
> - No internet at all? → **Air-Gapped** (same as on-prem, but verify `office-js/` is bundled)

---

## 3. Cloud Deployment (Microsoft 365)

### 3.1 Host the Add-in Assets

Upload the contents of `dist/` to a public HTTPS server:

```bash
# Example: Azure Static Web Apps, AWS S3 + CloudFront, or your own CDN
# The server must serve over HTTPS with a valid CA certificate
```

Verify the URLs are reachable:

```powershell
Invoke-WebRequest -Uri "https://classifier.contoso.com/taskpane.html" -Method HEAD
Invoke-WebRequest -Uri "https://classifier.contoso.com/assets/icon-32.png" -Method HEAD
```

### 3.2 Build the Cloud Manifest

```bash
npm run build:manifest:cloud -- --host classifier.contoso.com
```

This produces `dist/manifest.xml` with all URLs pointing to your public host.

### 3.3 Deploy via Microsoft 365 Admin Center

1. Go to [https://admin.microsoft.com](https://admin.microsoft.com)
2. Navigate to **Settings** → **Integrated apps**
3. Click **Upload custom apps**
4. Upload `dist/manifest.xml`
5. Assign to users or groups
6. Click **Deploy**

### 3.4 Verify on a Client

1. Open Word
2. Look for the **Classification** group on the **Home** tab
3. Click **Open Classifier**
4. The task pane should load from your public URL

---

## 4. On-Premises SharePoint App Catalog

### 4.1 Build the On-Prem Bundle

```bash
npm run build:onprem
npm run build:manifest:onprem -- --host classifier.internal.contoso.com
```

This bundles Office.js locally and produces a manifest with internal URLs.

### 4.2 Set Up Internal IIS

Follow [ONPREM_DEPLOYMENT.md](../ONPREM_DEPLOYMENT.md) Steps 2–4 for detailed
IIS setup. In brief:

1. Install IIS with Static Content
2. Request a corporate SSL certificate
3. Create the site with HTTPS binding
4. Copy `dist/` to `C:\inetpub\wwwroot\classifier\`

### 4.3 Create SharePoint App Catalog

1. Open **SharePoint Central Administration**
2. Go to **Manage service applications** → **App Management Service**
3. Click **App Catalog** → **Manage App Catalog**
4. Upload `dist/manifest.xml`

### 4.4 Register the Catalog on Client Machines

**Option A: Per-user (run as each user)**

```powershell
.\deploy\install-trusted-catalog.ps1 `
  -CatalogUrl "https://sharepoint.contoso.com/sites/appcatalog"
```

**Option B: Machine-wide (run as Administrator)**

```powershell
.\deploy\install-trusted-catalog.ps1 `
  -CatalogUrl "https://sharepoint.contoso.com/sites/appcatalog" `
  -AllUsers
```

**Option C: Group Policy (recommended for 50+ users)**

See [Section 10: Group Policy Deployment](#10-group-policy-deployment).

### 4.5 Verify

1. Restart Word
2. Look for the **Classification** group on the **Home** tab
3. Click **Diagnostics** to verify the environment

---

## 5. On-Premises File-Share Catalog

This is the simplest on-prem option when you don't have SharePoint Server.

### 5.1 Build and Host Assets

Same as Section 4.1 and 4.2:

```bash
npm run build:onprem
npm run build:manifest:onprem -- --host classifier.internal.contoso.com
```

Copy `dist/` to your internal IIS server.

### 5.2 Create the File-Share Catalog

On a file server:

```powershell
# Create the share
$sharePath = "C:\Shares\OfficeAddins"
New-Item -ItemType Directory -Path $sharePath -Force
New-SmbShare -Name "OfficeAddins" -Path $sharePath -FullAccess "Domain Users"

# Copy the manifest
Copy-Item "dist\manifest.xml" "$sharePath\oilgas-classifier.xml" -Force
```

### 5.3 Register the File Share as a Trusted Catalog

```powershell
# Per-user
.\deploy\install-trusted-catalog.ps1 `
  -CatalogUrl "\\fileserver\OfficeAddins"

# Machine-wide
.\deploy\install-trusted-catalog.ps1 `
  -CatalogUrl "\\fileserver\OfficeAddins" `
  -AllUsers
```

> **Note:** The manifest is read from the file share, but the add-in assets
> (HTML, JS, CSS) are still loaded from the HTTPS IIS server. Both must be
> accessible from the client.

### 5.4 Verify

Same as Section 4.5.

---

## 6. Air-Gapped Deployment

An air-gapped environment has **no internet access**. Every asset must be
served from internal infrastructure.

### 6.1 Verify Office.js is Bundled

The on-prem build **must** include `office-js/`:

```powershell
Test-Path "dist\office-js\office.js"
# Should return: True
```

If missing, re-run:

```bash
npm run build:onprem
```

### 6.2 Verify No External Dependencies

Check the built HTML files:

```powershell
# Should NOT contain any microsoft.com or office.net URLs
Select-String -Path "dist\*.html" -Pattern "(microsoft\.com|office\.net)" -NotMatch
```

### 6.3 Deploy to Internal IIS

Same as Section 4.2, but verify:
- The IIS server is **not** accessible from the internet
- DNS resolution works via internal DNS only
- The corporate CA cert is installed on all clients

### 6.4 Install Corporate CA Certificate

If your internal IIS uses a corporate CA certificate, install it on every
client machine:

```powershell
# Run as Administrator on each client
.\deploy\install-corporate-cert.ps1 `
  -CertPath "\\fileserver\certs\Contoso-CA.crt"
```

### 6.5 Verify Air-Gap

1. Disconnect the client from the internet (keep internal LAN connected)
2. Open Word
3. Verify the add-in loads and functions
4. Run **Diagnostics** → **Network Reachability** — it should show:
   - Office.js CDN: **Not reachable** (expected)
   - Internal URLs: **Reachable** (required)

---

## 7. Diagnose a Failed Installation

When an installation fails, **run this first**:

```powershell
.\deploy\diagnose-installation.ps1
```

This script checks:
1. **Office Installation** — Is Office 2016+ installed? Are Word and PowerPoint present?
2. **Certificates** — Is the corporate CA trusted? Is the dev cert present (dev envs)?
3. **Trusted Catalogs** — Is the catalog registered in HKCU or HKLM?
4. **Network Reachability** — Can the client reach the manifest, taskpane, and Office.js?
5. **WebView2** — Is the WebView2 runtime installed and up to date?
6. **Loopback Exemptions** — Are localhost exemptions in place (dev envs)?

### Interpreting the Output

| Status | Meaning | Action |
|--------|---------|--------|
| **PASS** | Check succeeded | No action needed |
| **FAIL** | Critical failure | Must fix before proceeding |
| **WARN** | Non-critical issue | May cause problems; review |
| **INFO** | Informational | For context only |

### Common FAIL Patterns

**Office not detected**
- Office is not installed, or it's Office 2013 (requires 2016+)
- Action: Install Office 2016+, Office LTSC 2021, or M365 Apps

**No catalogs registered**
- The trusted catalog has not been configured
- Action: Run `install-trusted-catalog.ps1`

**Manifest URL unreachable**
- The client cannot connect to the IIS server
- Action: Check DNS, firewall, and HTTPS certificate

**WebView2 not installed**
- The modern add-in runtime is missing
- Action: Download from [https://go.microsoft.com/fwlink/p/?LinkId=2124703](https://go.microsoft.com/fwlink/p/?LinkId=2124703)

**Corporate CA not found**
- The client doesn't trust the internal IIS certificate
- Action: Run `install-corporate-cert.ps1`

### Save the Report

The diagnostic script always writes a file:

```
diagnose-report.txt
```

Attach this file to your support ticket.

---

## 8. Common Errors and Fixes

### Error: "Your connection is not private" (certificate warning)

**Cause:** The client does not trust the IIS server's SSL certificate.

**Fix:**
```powershell
# Install the corporate CA root certificate
.\deploy\install-corporate-cert.ps1 -CertPath "\\fileserver\certs\Corp-CA.crt"
```

### Error: "Add-in not available" or ribbon group missing

**Cause 1:** Trusted catalog not registered.
```powershell
# Fix: Register the catalog
.\deploy\install-trusted-catalog.ps1 -CatalogUrl "https://your-catalog-url"
```

**Cause 2:** Office cache is stale.
```powershell
# Fix: Clear Office cache
Remove-Item -Recurse -Force "$env:LOCALAPPDATA\Microsoft\Office\16.0\Wef\" -ErrorAction SilentlyContinue
Remove-Item -Recurse -Force "$env:LOCALAPPDATA\Microsoft\Office\16.0\OfficeFileCache\" -ErrorAction SilentlyContinue
# Restart Word
```

### Error: "Task pane is blank" or "Loading..." forever

**Cause 1:** WebView2 runtime not installed.
- Fix: Download and install from Microsoft.

**Cause 2:** JavaScript file not reachable.
- Fix: Check IIS MIME types (`.js` must be `application/javascript`).

**Cause 3:** CORS headers missing (cloud only).
- Fix: Add `Access-Control-Allow-Origin: *` to your web server config.

### Error: "Office.js not loaded" (air-gapped)

**Cause:** Built with `build:cloud` instead of `build:onprem`.

**Fix:**
```bash
npm run build:onprem
```

Verify `dist/office-js/office.js` exists.

### Error: "The add-in could not be started"

**Cause:** API requirement sets not supported by the Office version.

**Fix:**
- The manifest requires WordApi 1.1 and PowerPointApi 1.1
- Office 2016+ supports these sets
- Run `diagnose-installation.ps1` to check the Office version

---

## 9. Rollback Procedure

### Step 1: Remove the Catalog Registration

```powershell
# Per-user
.\deploy\uninstall-trusted-catalog.ps1

# Machine-wide (run as Admin)
.\deploy\uninstall-trusted-catalog.ps1 -AllUsers
```

### Step 2: Remove from SharePoint App Catalog (if applicable)

1. Open the App Catalog site
2. Find **OilGas Document Classifier**
3. Click the ellipsis (…) → **Remove**

### Step 3: Remove from M365 Integrated Apps (if applicable)

1. Go to [https://admin.microsoft.com](https://admin.microsoft.com)
2. **Settings** → **Integrated apps**
3. Find the add-in → **Remove app**

### Step 4: Clear Office Cache on All Clients

Push via Group Policy or Intune:

```powershell
Remove-Item -Recurse -Force "$env:LOCALAPPDATA\Microsoft\Office\16.0\Wef\" -ErrorAction SilentlyContinue
Remove-Item -Recurse -Force "$env:LOCALAPPDATA\Microsoft\Office\16.0\OfficeFileCache\" -ErrorAction SilentlyContinue
```

### Step 5: Restart Office

Users must restart Word and PowerPoint for the ribbon to update.

---

## 10. Group Policy Deployment

For organizations with 50+ users, Group Policy is the most scalable deployment
method.

### 10.1 Install the ADMX Template

On your Group Policy management server:

```powershell
# Copy ADMX to the central store (or local PolicyDefinitions)
$centralStore = "\\domain.com\SYSVOL\domain.com\Policies\PolicyDefinitions"
Copy-Item "deploy\GroupPolicy\oilgas-classifier.admx" "$centralStore\" -Force

# Copy ADML to the language folder
$admlPath = "$centralStore\en-US"
New-Item -ItemType Directory -Path $admlPath -Force | Out-Null
Copy-Item "deploy\GroupPolicy\en-US\oilgas-classifier.adml" "$admlPath\" -Force
```

### 10.2 Create the GPO

1. Open **Group Policy Management** (`gpmc.msc`)
2. Right-click your target OU → **Create a GPO in this domain, and Link it here…**
3. Name it: `OilGas Document Classifier — Trusted Catalog`
4. Right-click → **Edit**

### 10.3 Configure Policies

Navigate to:

```
User Configuration
  → Policies
    → Administrative Templates
      → OilGas Document Classifier
```

Configure:

| Policy | Setting | Value |
|--------|---------|-------|
| **Trusted Catalog URL** | Enabled | `https://sharepoint.contoso.com/sites/appcatalog` |
| **Show Add-in in Ribbon Menu** | Enabled | (default: 1) |
| **Classification Policy Override URL** | Enabled or Not Configured | Leave blank to use built-in rules |

### 10.4 Force Policy Update

On a test client:

```powershell
gpupdate /force
```

Then run:

```powershell
.\deploy\diagnose-installation.ps1
```

Verify the catalog appears under **Trusted Catalogs**.

### 10.5 Verify Ribbon

Restart Word and confirm the **Classification** group appears.

---

## Quick Reference Card

```powershell
# === PRE-FLIGHT ===
.\deploy\diagnose-installation.ps1

# === INSTALL CATALOG (per-user) ===
.\deploy\install-trusted-catalog.ps1 -CatalogUrl "https://your-catalog-url"

# === INSTALL CATALOG (machine-wide) ===
.\deploy\install-trusted-catalog.ps1 -CatalogUrl "https://your-catalog-url" -AllUsers

# === INSTALL CORPORATE CA CERT ===
.\deploy\install-corporate-cert.ps1 -CertPath "\\server\certs\corp-ca.crt"

# === UNINSTALL ===
.\deploy\uninstall-trusted-catalog.ps1 -AllUsers

# === CLEAR OFFICE CACHE ===
Remove-Item -Recurse -Force "$env:LOCALAPPDATA\Microsoft\Office\16.0\Wef\" -ErrorAction SilentlyContinue
```

---

## Support

For issues not covered in this runbook:

1. Run `.\deploy\diagnose-installation.ps1`
2. Attach `diagnose-report.txt` to your support ticket
3. Include the output of `npx office-addin-manifest validate dist/manifest.xml`
