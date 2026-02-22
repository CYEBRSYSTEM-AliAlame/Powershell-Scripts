#Requires -Version 5.1
# Intune Remediation - Detection script for Copying TSS logs to share
# Runs in USER context to access share with user permissions.
# Looks for TSS report zip: TSS_<ComputerName>_*_Log-DND_SetupReport.zip
# Non-compliant (exit 1) when: share is reachable AND a TSS report zip exists that is not yet on the share (or share copy is older).
# Compliant (exit 0) when: share not reachable OR no TSS report zip found OR zip already on share and up to date.

$SharePath       = '\\corp.contoso.com\IT\Shared\Transfer\ITAdmin'
$MS_DATA         = 'C:\MS_DATA'
$ComputerName    = $env:COMPUTERNAME
$ZipNameSuffix   = '_Log-DND_SetupReport.zip'
$ZipNamePattern  = "TSS_${ComputerName}_*${ZipNameSuffix}"

# Check if share is reachable (runs as USER, should have access)
$shareReachable = $false
try {
    $shareReachable = Test-Path -LiteralPath $SharePath -PathType Container -ErrorAction Stop
} catch {
    $shareReachable = $false
}

if (-not $shareReachable) {
    exit 0   # Share not reachable - compliant (can't copy anyway)
}

# Check if there is a TSS report zip to copy
$zips = Get-ChildItem -LiteralPath $MS_DATA -Recurse -File -ErrorAction SilentlyContinue |
    Where-Object { $_.Name -like $ZipNamePattern }
if (-not $zips) {
    exit 0   # No TSS report zip - compliant (nothing to copy)
}

$latestZip = $zips | Sort-Object LastWriteTime -Descending | Select-Object -First 1
if (-not $latestZip) {
    exit 0
}

# Check if this zip is already on the share and up to date
$destZipPath = Join-Path $SharePath $latestZip.Name
if (Test-Path -LiteralPath $destZipPath -PathType Leaf -ErrorAction SilentlyContinue) {
    $shareZip = Get-Item -LiteralPath $destZipPath -ErrorAction SilentlyContinue
    if ($shareZip -and $shareZip.LastWriteTime -ge $latestZip.LastWriteTime) {
        exit 0   # Already on share and same or newer - compliant
    }
}

exit 1   # Share reachable and TSS report zip exists that needs copying - non-compliant
