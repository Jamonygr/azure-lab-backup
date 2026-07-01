# Azure Lab Backup

[![Terraform](https://github.com/Jamonygr/azure-lab-backup/actions/workflows/terraform.yml/badge.svg)](https://github.com/Jamonygr/azure-lab-backup/actions/workflows/terraform.yml)
[![Terraform](https://img.shields.io/badge/Terraform->=1.9.0-623CE4?logo=terraform)](https://terraform.io)
[![AzureRM](https://img.shields.io/badge/AzureRM-~>4.0-0078D4?logo=microsoftazure)](https://registry.terraform.io/providers/hashicorp/azurerm/latest)
[![License](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)

Azure Lab Backup is a focused, deployable sandbox for learning Azure Backup, recovery, monitoring, and ransomware-resilience patterns. It follows the same structure as the Azure Landing Zone Lab: root orchestration, reusable modules, environment profiles, feature toggles, validation scripts, and workshop-ready documentation.

## Overview

This V1 lab focuses on practical, cost-aware backup operations:

- Recovery Services Vault with soft delete, storage redundancy, optional immutability, and optional Cross Region Restore.
- Azure VM backup using a small Windows VM workload and daily/weekly/monthly retention.
- Azure Files backup using a protected file share and file-share backup policy.
- Backup monitoring with Log Analytics diagnostics, Action Group, and failed-job alert hook.
- Optional Resource Guard association for a teachable multi-user authorization demo.
- Restore-drill documentation and validation script for hands-on checks.

Additional operational documentation is tracked in the [wiki folder](wiki/Home.md).

## Documentation Map

| Guide | Use it for |
|-------|------------|
| [Architecture](docs/architecture.md) | Resource topology, profile design, and major decisions |
| [Restore drill](docs/restore-drill.md) | Hands-on VM, Azure Files, and monitoring recovery evidence |
| [Security and ransomware resilience](docs/security-ransomware-resilience.md) | Soft delete, immutability, Cross Region Restore, and Resource Guard |
| [Monitoring and KQL](docs/monitoring-kql.md) | Log Analytics queries and alerting story |
| [Facilitator guide](docs/facilitator-guide.md) | 90-minute community or internal workshop flow |
| [Quality checklist](docs/checklist.md) | Pre-demo and pre-publish validation |

## Architecture

```text
rg-backup-<env>-<region>
  Recovery Services Vault
    VM backup policy
    Azure Files backup policy

rg-backup-workload-<env>-<region>
  VNet + subnet + NSG
  Windows lab VM
  Storage account + Azure Files share

rg-backup-monitoring-<env>-<region>
  Log Analytics workspace
  Vault diagnostic setting
  Action Group
  Scheduled query alert
```

## Master Control Panel

Set these values in `terraform.tfvars` or one of the files in `environments/`.

| Flag | What it adds | Default |
|------|--------------|---------|
| `deploy_lab_vm` | Small Windows VM workload for backup testing | `true` |
| `deploy_vm_backup` | VM backup policy and protected VM item | `true` |
| `deploy_file_share_backup` | Storage account, file share, and protected Azure Files item | `true` |
| `deploy_monitoring` | Log Analytics, diagnostics, and alert hooks | `true` |
| `enable_soft_delete` | Keeps backup soft delete mandatory for the lab | `true` |
| `enable_immutability` | Vault immutability in `Unlocked` mode | `false` |
| `enable_cross_region_restore` | Cross Region Restore for GRS vaults | `false` |
| `enable_resource_guard` | Resource Guard association for Azure Backup multi-user authorization | `false` |
| `enable_backup_alerts` | Built-in Azure Monitor alerts and optional scheduled-query alert | `true` |

## Deployment Profiles

| Profile | File | Best for | Posture |
|---------|------|----------|---------|
| Cheap lab | `environments/cheap-lab.tfvars` | First deployment and quick review | One small VM, VM backup, no monitoring, no file share backup |
| Lab | `environments/lab.tfvars` | Full V1 learning path | VM backup, Azure Files backup, monitoring, practical retention |
| Security | `environments/security.tfvars` | Ransomware-resilience discussion | GRS vault, Cross Region Restore, soft delete, unlocked immutability, Resource Guard, longer retention |

Start with `cheap-lab` when validating the Terraform shape. Use `lab` when you want the complete VM + Azure Files scenario.

## Quick Start

```powershell
az login
az account set --subscription "<subscription-id>"

terraform init
terraform plan -var-file="environments/cheap-lab.tfvars"
terraform apply -var-file="environments/cheap-lab.tfvars"
```

For a full V1 deployment:

```powershell
terraform plan -var-file="environments/lab.tfvars"
terraform apply -var-file="environments/lab.tfvars"
```

## Backup And Recovery Scenarios

| Scenario | Objective | What to inspect |
|----------|-----------|-----------------|
| VM protection | Confirm the lab VM is protected by policy | Vault > Backup items > Azure Virtual Machine |
| File-share protection | Confirm the Azure Files share is registered and protected | Vault > Backup items > Azure Storage |
| Retention review | Compare daily, weekly, and monthly recovery-point rules | Backup policies |
| Soft-delete posture | Learn how accidental deletion is recoverable | Vault properties and backup item lifecycle |
| Immutability posture | Demonstrate ransomware-resilience settings safely | Security profile, `enable_immutability = true` |
| Multi-user authorization | Demonstrate Resource Guard mechanics | Security profile, `enable_resource_guard = true` |
| Failed-job alerting | Route backup telemetry into Log Analytics | Diagnostic settings, scheduled query alert |
| Restore drill | Practice restore validation without changing the Terraform design | `docs/restore-drill.md` |

## Cost Notes

- `LocallyRedundant` vault storage is the default to keep the lab inexpensive.
- `GeoRedundant` plus Cross Region Restore is reserved for the security profile.
- Azure Backup soft delete is secure-by-default in current AzureRM, so this lab requires `enable_soft_delete = true`.
- The cheap profile disables file-share backup and monitoring.
- The lab VM defaults to burstable sizes and no public IP.
- Log Analytics has a daily quota to limit ingestion.
- Resource Guard is disabled except in the security profile so the main lab remains easy to destroy.

## Validation

Static validation:

```powershell
terraform fmt -check -recursive
terraform init -backend=false
terraform validate
terraform plan -var-file="environments/cheap-lab.tfvars"
terraform plan -var-file="environments/lab.tfvars"
terraform plan -var-file="environments/security.tfvars"
```

Teardown:

```powershell
terraform destroy -var-file="environments/lab.tfvars"
```

The Azure Files module includes a short destroy wait after backup protection is removed because Azure Backup can briefly hold a storage-account delete lock while unregistering the protected share.

Live validation after deployment:

```powershell
.\scripts\invoke-backup-validation.ps1 `
  -VaultResourceGroupName "rg-backup-lab-weu" `
  -VaultName "rsv-azbackup-lab-weu" `
  -VmName "vm-backup-lab-weu" `
  -StorageAccountName "<storage-account-output>" `
  -FileShareName "backup-lab-share" `
  -MonitoringResourceGroupName "rg-backup-monitoring-lab-weu" `
  -WorkspaceName "law-backup-lab-weu" `
  -ResourceGuardId "<resource-guard-id-if-enabled>"
```

## Module Map

| Module | Responsibility |
|--------|----------------|
| `modules/recovery-vault` | Recovery Services Vault security and redundancy settings |
| `modules/lab-vm` | Minimal Windows VM workload and network |
| `modules/vm-backup` | VM backup policy and protected VM item |
| `modules/file-share-backup` | Storage account, file share, backup container, policy, and protected share |
| `modules/monitoring` | Log Analytics, vault diagnostics, Action Group, and failed-job alert |

## V2 Ideas

- Backup Vault and Azure Data Protection workloads.
- Blob backup.
- Azure Disk backup.
- Azure Site Recovery replication and recovery plans.
- Resource Guard and multi-user authorization patterns.
- Private endpoint patterns for backup-adjacent services.
