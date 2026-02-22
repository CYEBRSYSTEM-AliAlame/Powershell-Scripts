#Requires -Version 5.1
# Intune Remediation - Detection script for TSS DND_SetupReport
# Always return non-compliant (exit 1) so remediation runs every time Intune evaluates.
# Control how often it runs via the assignment: set "Run script every" to e.g. 1 day so TSS doesn't run every 30 min.

exit 1
