#Requires -Version 5.1
# Intune Remediation - Remediation script for TSS DND_SetupReport
# Assumes TSS is already deployed to C:\MS_DATA\TSS via Win32 app.
# Simply runs TSS.ps1 -CollectLog DND_SetupReport (output goes to C:\MS_DATA\TSS_<ComputerName>_*)

$MS_DATA     = 'C:\MS_DATA'
$TSSRoot     = Join-Path $MS_DATA 'TSS'
$TSSPs1      = Join-Path $TSSRoot 'TSS.ps1'

# Verify TSS is installed (should be deployed by Win32 app)
if (-not (Test-Path -LiteralPath $TSSPs1 -PathType Leaf)) {
    Write-Error "TSS.ps1 not found at $TSSPs1. Ensure the TSS Win32 app is deployed first."
    exit 1
}

# Run TSS DND_SetupReport
Set-ExecutionPolicy -Scope Process -ExecutionPolicy RemoteSigned -Force

try {
    Push-Location $TSSRoot
    # -noUpdate avoids TSS prompting for update and exiting before running DND_SetupReport when run as SYSTEM
    & $TSSPs1 -CollectLog DND_SetupReport -AcceptEula -RemoteRun -noUpdate
} finally {
    Pop-Location
}

# TSS output is in C:\MS_DATA\TSS_<ComputerName>_* - logs remain there for manual collection or copy-to-share remediation
