# Architecture

This lab demonstrates Azure Backup operations with a deliberately small blast radius. It is designed for repeatable learning sessions, restore drills, and security posture conversations rather than production deployment as-is.

## Learning Objectives

- Deploy a Recovery Services Vault with configurable redundancy, built-in Azure Monitor alert settings, and optional immutability.
- Protect two common workloads: an Azure VM and an Azure Files share.
- Route backup diagnostics to Log Analytics for KQL-based operations.
- Compare cost-aware, full-lab, and security-focused deployment profiles.
- Demonstrate Resource Guard as a same-subscription multi-user authorization pattern, then discuss why production designs should place it in a separate administrative boundary.

## Resource Topology

```text
rg-backup-<env>-<region>
  rsv-<project>-<env>-<region>
    VM backup policy
    Azure Files backup policy

rg-backup-workload-<env>-<region>
  VNet + subnet + NSG
  Windows lab VM
  Storage account + Azure Files share

rg-backup-monitoring-<env>-<region>
  Log Analytics workspace
  Vault diagnostic setting
  Backup failure alert
  Optional email action group

rg-backup-guard-<env>-<region>
  Resource Guard
  Recovery Services Vault association
```

## Deployment Profiles

| Profile | File | Purpose | Notable settings |
|---------|------|---------|------------------|
| Cheap lab | `environments/cheap-lab.tfvars` | Fastest low-cost walkthrough | VM backup only, monitoring off, local redundant vault storage |
| Lab | `environments/lab.tfvars` | Full workshop path | VM backup, Azure Files backup, monitoring, practical retention |
| Security | `environments/security.tfvars` | Ransomware-resilience and audit discussion | GRS, Cross Region Restore, unlocked immutability, Resource Guard, longer retention |

## Design Choices

- Recovery Services Vault is used because the lab focuses on Azure VM and Azure Files backup. Azure Data Protection Backup Vault workloads are listed as a later expansion.
- Public VM access is disabled by default. If RDP is needed, enable it only with narrow `allowed_rdp_source_cidrs`.
- Soft delete is treated as mandatory in this lab. Disabling it would make the restore and ransomware-resilience story weaker.
- Immutability is `Unlocked` when enabled so the security profile remains teachable and destroyable.
- Cross Region Restore is only enabled with `GeoRedundant` vault storage.
- Resource Guard is optional and placed in the same subscription for a portable demo. Production designs should use stronger separation of duties.

## References

- [Azure Backup security features](https://learn.microsoft.com/en-us/azure/backup/security-overview)
- [Recovery Services Vault overview](https://learn.microsoft.com/en-us/azure/backup/backup-azure-recovery-services-vault-overview)
- [Create and configure Recovery Services vaults](https://learn.microsoft.com/en-us/azure/backup/backup-create-recovery-services-vault)

