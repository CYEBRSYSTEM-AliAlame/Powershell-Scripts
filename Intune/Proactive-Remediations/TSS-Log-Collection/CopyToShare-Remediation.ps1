#Requires -Version 5.1
# Intune Remediation - Remediation script for Copying TSS logs to share
# Runs in USER context to access share with user permissions.
# Finds the latest TSS report zip (TSS_<ComputerName>_*_Log-DND_SetupReport.zip) under C:\MS_DATA and copies it to the share.
# Logs all activity to C:\MS_DATA\TSS-CopyToShare-Remediation.log for troubleshooting.

$SharePath       = '\\corp.contoso.com\IT\Shared\Transfer\ITAdmin'
$MS_DATA         = 'C:\MS_DATA'
$ComputerName    = $env:COMPUTERNAME
$ZipNameSuffix   = '_Log-DND_SetupReport.zip'
$ZipNamePattern  = "TSS_${ComputerName}_*${ZipNameSuffix}"
$LogFile         = Join-Path $MS_DATA 'TSS-CopyToShare-Remediation.log'

function Write-RemediationLog {
    param(
        [string]$Message,
        [ValidateSet('INFO', 'WARN', 'ERROR', 'SUCCESS')]
        [string]$Level = 'INFO'
    )
    $timestamp = Get-Date -Format 'yyyy-MM-dd HH:mm:ss'
    $line      = "[$timestamp] [$Level] $Message"
    try {
        Add-Content -LiteralPath $LogFile -Value $line -ErrorAction Stop
    } catch {
        # Don't fail the script if logging fails (e.g. MS_DATA not writable)
        Write-Warning "Could not write to log file: $($_.Exception.Message)"
    }
}

# Ensure MS_DATA exists for logging (script may exit later if no TSS folders)
if (-not (Test-Path -LiteralPath $MS_DATA -PathType Container -ErrorAction SilentlyContinue)) {
    try { New-Item -Path $MS_DATA -ItemType Directory -Force -ErrorAction Stop | Out-Null } catch { }
}

Write-RemediationLog -Level INFO -Message "Remediation started. Computer: $ComputerName | User: $($env:USERNAME) | Share: $SharePath | MS_DATA: $MS_DATA"

# Find latest TSS report zip: TSS_<ComputerName>_*_Log-DND_SetupReport.zip (under MS_DATA, any depth)
Write-RemediationLog -Message "Looking for TSS report zip under $MS_DATA (pattern: $ZipNamePattern)"
$allZips = Get-ChildItem -LiteralPath $MS_DATA -Recurse -File -ErrorAction SilentlyContinue |
    Where-Object { $_.Name -like $ZipNamePattern }
if (-not $allZips) {
    Write-RemediationLog -Level ERROR -Message "No TSS report zip found under $MS_DATA (pattern: $ZipNamePattern)"
    Write-Error "No TSS report zip found under $MS_DATA (pattern: $ZipNamePattern)"
    exit 1
}

$zipCount = @($allZips).Count
Write-RemediationLog -Message "Found $zipCount matching zip(s). Selecting latest by LastWriteTime."
$latestZip = $allZips | Sort-Object LastWriteTime -Descending | Select-Object -First 1
if (-not $latestZip) {
    Write-RemediationLog -Level ERROR -Message "Failed to determine latest TSS report zip"
    Write-Error "Failed to determine latest TSS report zip"
    exit 1
}
Write-RemediationLog -Message "Latest zip: $($latestZip.Name) (FullName: $($latestZip.FullName))"

# Verify share is reachable
Write-RemediationLog -Message "Verifying share is reachable: $SharePath"
try {
    $shareReachable = Test-Path -LiteralPath $SharePath -PathType Container -ErrorAction Stop
    if (-not $shareReachable) {
        Write-RemediationLog -Level ERROR -Message "Share not found or not accessible: $SharePath"
        Write-Error "Share not found or not accessible: $SharePath"
        exit 1
    }
    Write-RemediationLog -Message "Share is reachable."
} catch {
    Write-RemediationLog -Level ERROR -Message "Cannot access share: $($_.Exception.Message)"
    Write-Error "Cannot access share $SharePath : $($_.Exception.Message)"
    exit 1
}

# Copy the single zip to the share (same file name; computer name is in the name so no collision)
$destZipPath = Join-Path $SharePath $latestZip.Name
Write-RemediationLog -Message "Destination on share: $destZipPath"

try {
    Write-RemediationLog -Message "Copying zip: $($latestZip.FullName) -> $destZipPath"
    Copy-Item -LiteralPath $latestZip.FullName -Destination $destZipPath -Force -ErrorAction Stop

    Write-RemediationLog -Level SUCCESS -Message "Copy completed successfully. File: $($latestZip.Name) -> $destZipPath"
    Write-Host "Successfully copied TSS report zip to $destZipPath"
    Write-RemediationLog -Message "Remediation finished. Exit code: 0 (Success)"
    exit 0
} catch [System.UnauthorizedAccessException] {
    Write-RemediationLog -Level ERROR -Message "Access denied to share. User may not have Write permission on $SharePath"
    Write-Error "Access denied to share $SharePath. Ensure the logged-in user has Write permission on the share."
    Write-RemediationLog -Message "Remediation finished. Exit code: 1 (Access denied)"
    exit 1
} catch {
    Write-RemediationLog -Level ERROR -Message "Copy to share failed: $($_.Exception.Message)"
    Write-Error "Copy to share failed: $($_.Exception.Message)"
    Write-RemediationLog -Message "Remediation finished. Exit code: 1 (Copy failed)"
    exit 1
}
