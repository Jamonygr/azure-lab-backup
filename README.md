# Azure Backup Terraform Lab

[![Terraform](https://img.shields.io/badge/Terraform->=1.9.0-623CE4?logo=terraform)](https://terraform.io)
[![AzureRM](https://img.shields.io/badge/AzureRM-~>4.0-0078D4?logo=microsoftazure)](https://registry.terraform.io/providers/hashicorp/azurerm/latest)
[![License](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)

Azure Backup Terraform Lab is a focused, deployable sandbox for learning backup and recovery patterns in Azure. It follows the same structure as the Azure Landing Zone Lab: root orchestration, reusable modules, environment profiles, feature toggles, and validation scripts.

## Overview

This V1 lab focuses on practical, cost-aware backup operations:

- Recovery Services Vault with soft delete, storage redundancy, optional immutability, and optional Cross Region Restore.
- Azure VM backup using a small Windows VM workload and daily/weekly/monthly retention.
- Azure Files backup using a protected file share and file-share backup policy.
- Backup monitoring with Log Analytics diagnostics, Action Group, and failed-job alert hook.
- Restore-drill documentation and validation script for hands-on checks.

Additional operational documentation is tracked in the [wiki folder](wiki/Home.md).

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
| `enable_soft_delete` | Documents the secure-by-default soft-delete posture; keep `true` | `true` |
| `enable_immutability` | Vault immutability in `Unlocked` mode | `false` |
| `enable_cross_region_restore` | Cross Region Restore for GRS vaults | `false` |

## Deployment Profiles

| Profile | File | Best for | Posture |
|---------|------|----------|---------|
| Cheap lab | `environments/cheap-lab.tfvars` | First deployment and quick review | One small VM, VM backup, no monitoring, no file share backup |
| Lab | `environments/lab.tfvars` | Full V1 learning path | VM backup, Azure Files backup, monitoring, practical retention |
| Security | `environments/security.tfvars` | Ransomware-resilience discussion | GRS vault, Cross Region Restore, soft delete, unlocked immutability, longer retention |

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
| Failed-job alerting | Route backup telemetry into Log Analytics | Diagnostic settings, scheduled query alert |
| Restore drill | Practice restore validation without changing the Terraform design | `docs/restore-drill.md` |

## Cost Notes

- `LocallyRedundant` vault storage is the default to keep the lab inexpensive.
- `GeoRedundant` plus Cross Region Restore is reserved for the security profile.
- Azure Backup soft delete is secure-by-default in current AzureRM, so this lab requires `enable_soft_delete = true`.
- The cheap profile disables file-share backup and monitoring.
- The lab VM defaults to burstable sizes and no public IP.
- Log Analytics has a daily quota to limit ingestion.

## Validation

Static validation:

```powershell
terraform fmt -check -recursive
terraform init -backend=false
terraform validate
terraform plan -var-file="environments/cheap-lab.tfvars"
terraform plan -var-file="environments/lab.tfvars"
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
  -WorkspaceName "law-backup-lab-weu"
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
