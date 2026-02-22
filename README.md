# PowerShell Scripts — Microsoft Intune, Entra ID & Modern Endpoint Management

A curated collection of production-ready PowerShell scripts and supporting tooling for Microsoft cloud-managed environments. Every script in this repository has been written for real-world enterprise deployments and tested against live Intune tenants.

---

## Scope

This repository covers automation across the Microsoft Modern Work and Security stack:

- **Microsoft Intune** — Proactive Remediations, Win32 app packaging, device configuration, compliance policies
- **Microsoft Entra ID** — Identity automation, Conditional Access, group management
- **Windows Endpoint Management** — Diagnostic collection, remediation pipelines, device lifecycle
- **Microsoft TSS (TroubleShootingScript)** — Automated log collection and delivery workflows

Scripts are designed to run in enterprise environments with Hybrid Entra Join, Kerberos-authenticated UNC shares, and Zero Trust network access (Zscaler ZPA / traditional VPN).

---

## Repository Structure

```
Intune/
├── Proactive-Remediations/
│   └── TSS-Log-Collection/         # Automated TSS diagnostic log collection and share delivery
│       ├── TSS-Run-Detection.ps1
│       ├── TSS-Run-Remediation.ps1
│       ├── CopyToShare-Detection.ps1
│       ├── CopyToShare-Remediation.ps1
│       └── README.md
└── Win32-Apps/
    └── TSS-Deployment/             # Win32 app packaging scripts for deploying Microsoft TSS
        ├── install.cmd
        ├── Win32-Detect.ps1
        └── README.md
```

---

## Usage

Each subfolder contains its own `README.md` with:

- Purpose and design rationale
- Intune configuration requirements (run context, schedule, detection rules)
- Required variables to update before deployment
- Troubleshooting guidance

Read the subfolder README before deploying any script to a production tenant.

---

## Standards

- All scripts require **PowerShell 5.1** or later (`#Requires -Version 5.1`)
- Scripts are written for **64-bit PowerShell** — configure Intune accordingly
- No hardcoded credentials or tenant-specific identifiers — all environment-specific values are declared as clearly labelled variables at the top of each script
- Execution context (SYSTEM vs USER) is documented in every script header

---

## Contributing

Scripts in this repository represent field-tested solutions. If you adapt a script for a different use case, update the variable declarations and header comments to reflect the new scope before sharing.

---

*Maintained by the CyberSystem engineering team — cybersystem.ca*
