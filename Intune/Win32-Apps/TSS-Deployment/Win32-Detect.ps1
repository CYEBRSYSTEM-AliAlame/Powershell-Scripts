#Requires -Version 5.1
# Win32 App Detection Script for TSS
# Returns exit 0 if TSS is installed (C:\MS_DATA\TSS\TSS.ps1 exists), exit 1 if not installed.

$TSSRoot = 'C:\MS_DATA\TSS'
$TSSPs1  = Join-Path $TSSRoot 'TSS.ps1'

if (Test-Path -LiteralPath $TSSPs1 -PathType Leaf) {
    exit 0   # Installed - compliant
} else {
    exit 1   # Not installed - non-compliant
}
