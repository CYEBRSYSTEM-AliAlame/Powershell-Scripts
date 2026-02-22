# Intune Win32 App — Microsoft TSS Deployment

Packages and deploys the Microsoft TSS (TroubleShootingScript) toolset to managed endpoints via Intune Win32 app delivery. TSS is installed to `C:\MS_DATA\TSS` and detected by the presence of `TSS.ps1`.

---

## Overview

TSS must be present on the endpoint before any TSS-based Proactive Remediation can run. This Win32 app handles the initial deployment and any subsequent updates by replacing the existing installation on each version push.

The install script runs as **SYSTEM**, so no user interaction or elevation prompt is required.

---

## Files

| File | Purpose |
|---|---|
| `install.cmd` | Copies the TSS folder from the package source to `C:\MS_DATA\TSS`; handles clean reinstalls |
| `Win32-Detect.ps1` | Detection script — exits 0 if `C:\MS_DATA\TSS\TSS.ps1` exists, exits 1 if not |

---

## Packaging for Intune

1. Place `install.cmd`, `Win32-Detect.ps1`, and the TSS folder (containing `TSS.ps1` and all supporting modules) in the same directory
2. Package using the [Microsoft Win32 Content Prep Tool](https://github.com/microsoft/Microsoft-Win32-Content-Prep-Tool):
   ```
   IntuneWinAppUtil.exe -c <source_folder> -s install.cmd -o <output_folder>
   ```
3. Upload the resulting `.intunewin` file to Intune

---

## Intune Win32 App Configuration

| Setting | Value |
|---|---|
| Install command | `install.cmd` |
| Uninstall command | `cmd /c rd /s /q "C:\MS_DATA\TSS"` |
| Install behavior | **System** |
| Detection method | PowerShell script (`Win32-Detect.ps1`), or File rule: `C:\MS_DATA\TSS\TSS.ps1` exists |
| Architecture | 64-bit |

---

## Notes

- The install script removes any existing `C:\MS_DATA\TSS` installation before copying — this ensures clean updates when a new TSS version is packaged
- `C:\MS_DATA` is the default output path used by TSS for all diagnostic collections; do not change the installation target
- Deploy this app and confirm **Installed** status in Intune reporting before enabling any TSS-based Proactive Remediations
