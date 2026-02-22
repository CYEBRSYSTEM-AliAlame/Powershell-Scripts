# Intune Proactive Remediations — TSS Log Collection & Share Delivery

Automates the end-to-end collection of Microsoft TSS (TroubleShootingScript) diagnostic logs on Intune-managed endpoints and delivers them to a central UNC share — without any manual intervention from the end user.

---

## Overview

Microsoft TSS must run as **SYSTEM** to access kernel-level data and protected registry hives. However, UNC share authentication relies on **Kerberos**, which requires a domain user token — SYSTEM has no network identity and cannot authenticate to a file server. This is the core constraint this solution is designed around.

The pipeline is split into two separate Proactive Remediations:

| Remediation | Run Context | Purpose |
|---|---|---|
| **Remediation 1** — TSS Run | SYSTEM | Executes `TSS.ps1 -CollectLog DND_SetupReport`, produces the diagnostic zip |
| **Remediation 2** — Copy to Share | USER | Copies the latest zip to the UNC share using the logged-in user's Kerberos credentials |

---

## Files

| File | Role | Intune Context |
|---|---|---|
| `TSS-Run-Detection.ps1` | Always exits 1 (non-compliant) — frequency is controlled by the assignment schedule | SYSTEM |
| `TSS-Run-Remediation.ps1` | Runs `TSS.ps1 -CollectLog DND_SetupReport -AcceptEula -RemoteRun -noUpdate` | SYSTEM |
| `CopyToShare-Detection.ps1` | Checks whether the latest local zip is already on the share and current | USER |
| `CopyToShare-Remediation.ps1` | Copies the latest zip to the share; writes a persistent log to `C:\MS_DATA\TSS-CopyToShare-Remediation.log` | USER |

---

## Prerequisites

- Microsoft TSS toolset deployed to `C:\MS_DATA\TSS\TSS.ps1` via the Win32 app in `../../Win32-Apps/TSS-Deployment/`
- UNC share with **Modify** permission granted to the relevant user accounts (both share and NTFS)
- Logged-in user session present on the device when Remediation 2 evaluates (USER context remediations do not run at the lock screen)

### Network Access

The USER context remediation resolves and connects to the UNC share using the logged-in user's credentials. If your environment uses:

- **Zscaler Private Access (ZPA):** ensure an App Connector is deployed on the file server's network segment with an Application Segment covering the file server FQDN on TCP 445. Configure Private DNS in the ZPA portal so the internal domain resolves through the tunnel. No client-side changes are required.
- **Traditional VPN:** the user must be connected to VPN before Remediation 2 evaluates. The detection script exits 0 (compliant) if the share is unreachable, so missed evaluations are safe — the next cycle will retry.

---

## Configuration

Before deploying, update the following variable in **both** `CopyToShare-Detection.ps1` and `CopyToShare-Remediation.ps1`:

```powershell
$SharePath = '\\corp.contoso.com\IT\Shared\Transfer\ITAdmin'
```

Replace with the actual UNC path to your collection share.

If you are collecting a different TSS log type, also update `$ZipNameSuffix` in both scripts to match the TSS output pattern for your collection.

---

## Intune Configuration

**Remediation 1 (TSS Run):**
- Detection script: `TSS-Run-Detection.ps1`
- Remediation script: `TSS-Run-Remediation.ps1`
- Run as: **SYSTEM**
- Run in 64-bit PowerShell: **Yes**
- Schedule: Daily (or match your diagnostic collection cadence)

**Remediation 2 (Copy to Share):**
- Detection script: `CopyToShare-Detection.ps1`
- Remediation script: `CopyToShare-Remediation.ps1`
- Run as: **USER** ← critical; SYSTEM will fail with Access Denied on the share
- Run in 64-bit PowerShell: **Yes**
- Schedule: Hourly (fast, low-impact; retries are safe)

---

## Troubleshooting

Every run of `CopyToShare-Remediation.ps1` appends to `C:\MS_DATA\TSS-CopyToShare-Remediation.log`.

| Log Entry | Likely Cause |
|---|---|
| `[ERROR] No TSS report zip found` | Remediation 1 has not run yet, or TSS failed to produce output |
| `[ERROR] Share not found or not accessible` | User is not on VPN / ZPA tunnel is not established, or share path is incorrect |
| `[ERROR] Access denied` | Remediation 2 is running as SYSTEM instead of USER, or the user account lacks Modify permission on the share |
| `[ERROR] Copy failed` | Network interruption during transfer, or share is read-only |
