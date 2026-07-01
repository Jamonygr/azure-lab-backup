# =============================================================================
# AZURE BACKUP LAB - ROOT ORCHESTRATION
# Recovery Services Vault | VM Backup | Azure Files Backup | Monitoring
# =============================================================================

terraform {
  required_version = ">= 1.9.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.6"
    }
    time = {
      source  = "hashicorp/time"
      version = "~> 0.12"
    }
  }
}

provider "azurerm" {
  subscription_id = var.subscription_id

  features {
    resource_group {
      prevent_deletion_if_contains_resources = false
    }
    virtual_machine {
      delete_os_disk_on_deletion     = true
      skip_shutdown_and_force_delete = false
    }
  }
}

# =============================================================================
# RANDOM VALUES
# =============================================================================

resource "random_string" "suffix" {
  length  = 5
  special = false
  upper   = false
}

resource "random_password" "admin_password" {
  length           = 20
  special          = true
  min_upper        = 1
  min_lower        = 1
  min_numeric      = 1
  min_special      = 1
  override_special = "!@#%&*()-_=+[]{}:?,."
}

# =============================================================================
# RESOURCE GROUPS
# =============================================================================

resource "azurerm_resource_group" "backup" {
  name     = "rg-backup-${local.environment}-${local.location_short}"
  location = var.location
  tags     = local.common_tags
}

resource "azurerm_resource_group" "workload" {
  count    = var.deploy_lab_vm || var.deploy_file_share_backup ? 1 : 0
  name     = "rg-backup-workload-${local.environment}-${local.location_short}"
  location = var.location
  tags     = local.common_tags
}

resource "azurerm_resource_group" "monitoring" {
  count    = var.deploy_monitoring ? 1 : 0
  name     = "rg-backup-monitoring-${local.environment}-${local.location_short}"
  location = var.location
  tags     = local.common_tags
}

resource "azurerm_resource_group" "resource_guard" {
  count    = var.enable_resource_guard ? 1 : 0
  name     = "rg-backup-guard-${local.environment}-${local.location_short}"
  location = var.location
  tags = merge(local.common_tags, {
    Purpose = "Azure Backup Resource Guard"
  })
}

# =============================================================================
# RECOVERY SERVICES VAULT
# =============================================================================

module "recovery_vault" {
  source = "./modules/recovery-vault"

  vault_name          = "rsv-${local.project}-${local.environment}-${local.location_short}"
  location            = var.location
  resource_group_name = azurerm_resource_group.backup.name
  tags                = local.common_tags

  storage_mode_type             = var.backup_storage_redundancy
  immutability                  = local.backup_vault_immutability
  cross_region_restore_enabled  = var.enable_cross_region_restore
  public_network_access_enabled = var.enable_vault_public_network_access

  alerts_for_all_job_failures_enabled            = var.enable_backup_alerts
  alerts_for_critical_operation_failures_enabled = var.enable_backup_alerts
}

# =============================================================================
# MULTI-USER AUTHORIZATION DEMO - RESOURCE GUARD
# =============================================================================

resource "azurerm_data_protection_resource_guard" "this" {
  count = var.enable_resource_guard ? 1 : 0

  name                = "dprg-${local.project}-${local.environment}-${local.location_short}"
  location            = var.location
  resource_group_name = azurerm_resource_group.resource_guard[0].name

  vault_critical_operation_exclusion_list = var.resource_guard_critical_operation_exclusions

  tags = merge(local.common_tags, {
    Purpose = "Azure Backup Multi-user Authorization"
  })
}

resource "azurerm_recovery_services_vault_resource_guard_association" "this" {
  count = var.enable_resource_guard ? 1 : 0

  vault_id          = module.recovery_vault.vault_id
  resource_guard_id = azurerm_data_protection_resource_guard.this[0].id
}

# =============================================================================
# TEST WORKLOAD - MINIMAL WINDOWS VM
# =============================================================================

module "lab_vm" {
  source = "./modules/lab-vm"
  count  = var.deploy_lab_vm ? 1 : 0

  environment         = local.environment
  location            = var.location
  location_short      = local.location_short
  resource_group_name = local.workload_resource_group_name
  tags                = local.common_tags

  vm_name                  = "vm-backup-${local.environment}-${local.location_short}"
  vm_size                  = var.vm_size
  admin_username           = var.admin_username
  admin_password           = local.effective_admin_password
  address_space            = var.workload_address_space
  subnet_prefix            = var.workload_subnet_prefix
  enable_public_ip         = var.enable_vm_public_ip
  allowed_rdp_source_cidrs = var.allowed_rdp_source_cidrs
  encryption_at_host       = var.enable_vm_encryption_at_host
}

# =============================================================================
# VM BACKUP
# =============================================================================

module "vm_backup" {
  source = "./modules/vm-backup"
  count  = var.deploy_vm_backup && var.deploy_lab_vm ? 1 : 0

  policy_name                        = "bkpol-vm-${local.environment}-${local.location_short}"
  recovery_vault_name                = module.recovery_vault.vault_name
  recovery_vault_resource_group_name = azurerm_resource_group.backup.name
  source_vm_id                       = module.lab_vm[0].vm_id

  timezone                 = var.backup_timezone
  backup_time              = var.backup_time
  daily_retention_days     = var.daily_retention_days
  weekly_retention_weeks   = var.weekly_retention_weeks
  monthly_retention_months = var.monthly_retention_months

  tags = local.common_tags
}

# =============================================================================
# AZURE FILES BACKUP
# =============================================================================

module "file_share_backup" {
  source = "./modules/file-share-backup"
  count  = var.deploy_file_share_backup ? 1 : 0

  environment         = local.environment
  location            = var.location
  location_short      = local.location_short
  resource_group_name = local.workload_resource_group_name
  tags                = local.common_tags

  storage_account_name               = local.storage_account_name
  storage_replication_type           = var.file_share_storage_replication_type
  file_share_name                    = var.file_share_name
  file_share_quota_gb                = var.file_share_quota_gb
  recovery_vault_name                = module.recovery_vault.vault_name
  recovery_vault_resource_group_name = azurerm_resource_group.backup.name
  policy_name                        = "bkpol-afs-${local.environment}-${local.location_short}"

  timezone                 = var.backup_timezone
  backup_time              = var.backup_time
  daily_retention_days     = var.daily_retention_days
  weekly_retention_weeks   = var.weekly_retention_weeks
  monthly_retention_months = var.monthly_retention_months
}

# =============================================================================
# MONITORING
# =============================================================================

module "monitoring" {
  source = "./modules/monitoring"
  count  = var.deploy_monitoring ? 1 : 0

  environment         = local.environment
  location            = var.location
  location_short      = local.location_short
  resource_group_name = azurerm_resource_group.monitoring[0].name
  tags                = local.common_tags

  recovery_vault_id   = module.recovery_vault.vault_id
  recovery_vault_name = module.recovery_vault.vault_name

  log_retention_days = var.log_retention_days
  log_daily_quota_gb = var.log_daily_quota_gb
  alert_email        = var.alert_email
  enable_alerts      = var.enable_backup_alerts
}
