# =============================================================================
# AZURE BACKUP LAB - VARIABLES
# =============================================================================

variable "subscription_id" {
  description = "Azure subscription ID. Leave null to use the current Azure CLI/default provider context."
  type        = string
  default     = null
}

variable "project" {
  description = "Short project name used in resource names."
  type        = string
  default     = "azbackup"
}

variable "environment" {
  description = "Environment name used in resource names and tags."
  type        = string
  default     = "lab"
}

variable "location" {
  description = "Azure region."
  type        = string
  default     = "West Europe"
}

variable "owner" {
  description = "Owner tag value."
  type        = string
  default     = "Your-Name"
}

variable "repository_url" {
  description = "Repository URL tag value."
  type        = string
  default     = "https://github.com/Jamonygr/azure-lab-backup"
}

variable "extra_tags" {
  description = "Extra tags merged into the standard tag set."
  type        = map(string)
  default     = {}
}

# -----------------------------------------------------------------------------
# Deployment flags
# -----------------------------------------------------------------------------

variable "deploy_lab_vm" {
  description = "Deploy a small Windows VM workload for backup testing."
  type        = bool
  default     = true
}

variable "deploy_vm_backup" {
  description = "Protect the lab VM with an Azure Backup policy."
  type        = bool
  default     = true

  validation {
    condition     = !var.deploy_vm_backup || var.deploy_lab_vm
    error_message = "deploy_vm_backup requires deploy_lab_vm = true in this V1 lab."
  }
}

variable "deploy_file_share_backup" {
  description = "Deploy and protect an Azure Files share."
  type        = bool
  default     = true
}

variable "deploy_monitoring" {
  description = "Deploy Log Analytics, vault diagnostic settings, and alert hooks."
  type        = bool
  default     = true
}

variable "enable_backup_alerts" {
  description = "Enable Azure Monitor backup alerts. When monitoring is deployed, also create a scheduled-query alert for failed backup jobs."
  type        = bool
  default     = true
}

variable "enable_soft_delete" {
  description = "Keep soft delete enabled for backup items. AzureRM v4 treats this as secure-by-default, so this lab requires true."
  type        = bool
  default     = true

  validation {
    condition     = var.enable_soft_delete
    error_message = "Azure Backup soft delete is secure-by-default in current AzureRM; keep enable_soft_delete = true."
  }
}

variable "enable_immutability" {
  description = "Enable vault immutability in Unlocked mode. Locked immutability is intentionally not used for a destroyable lab."
  type        = bool
  default     = false
}

variable "enable_cross_region_restore" {
  description = "Enable Cross Region Restore. Requires GeoRedundant vault storage."
  type        = bool
  default     = false

  validation {
    condition     = !var.enable_cross_region_restore || var.backup_storage_redundancy == "GeoRedundant"
    error_message = "enable_cross_region_restore requires backup_storage_redundancy = \"GeoRedundant\"."
  }
}

variable "enable_resource_guard" {
  description = "Create a Resource Guard and associate it with the Recovery Services Vault to demonstrate Azure Backup multi-user authorization. For production, place Resource Guard in a separate administrative boundary."
  type        = bool
  default     = false
}

variable "resource_guard_critical_operation_exclusions" {
  description = "Critical operations to exclude from Resource Guard protection. Keep empty to protect all supported critical operations in the lab."
  type        = list(string)
  default     = []
}

# -----------------------------------------------------------------------------
# Backup configuration
# -----------------------------------------------------------------------------

variable "backup_storage_redundancy" {
  description = "Recovery Services Vault storage redundancy."
  type        = string
  default     = "LocallyRedundant"

  validation {
    condition     = contains(["LocallyRedundant", "GeoRedundant", "ZoneRedundant"], var.backup_storage_redundancy)
    error_message = "backup_storage_redundancy must be LocallyRedundant, GeoRedundant, or ZoneRedundant."
  }
}

variable "enable_vault_public_network_access" {
  description = "Allow public network access to the Recovery Services Vault control plane. Keep true for this portable lab unless private access patterns are added."
  type        = bool
  default     = true
}

variable "backup_timezone" {
  description = "Timezone used by backup policies."
  type        = string
  default     = "UTC"
}

variable "backup_time" {
  description = "Daily backup time in HH:MM 24-hour format."
  type        = string
  default     = "02:00"

  validation {
    condition     = can(regex("^([01][0-9]|2[0-3]):[0-5][0-9]$", var.backup_time))
    error_message = "backup_time must use HH:MM 24-hour format, for example 02:00."
  }
}

variable "daily_retention_days" {
  description = "Number of daily recovery points to retain."
  type        = number
  default     = 7
}

variable "weekly_retention_weeks" {
  description = "Number of weekly recovery points to retain."
  type        = number
  default     = 4
}

variable "monthly_retention_months" {
  description = "Number of monthly recovery points to retain."
  type        = number
  default     = 3
}

# -----------------------------------------------------------------------------
# Lab VM configuration
# -----------------------------------------------------------------------------

variable "vm_size" {
  description = "Lab VM size."
  type        = string
  default     = "Standard_B2s"
}

variable "admin_username" {
  description = "Local administrator username for the lab VM."
  type        = string
  default     = "azureadmin"
}

variable "admin_password" {
  description = "Optional local administrator password. Prefer TF_VAR_admin_password or a private terraform.tfvars file."
  type        = string
  default     = null
  sensitive   = true
}

variable "workload_address_space" {
  description = "Address space for the lab workload VNet."
  type        = list(string)
  default     = ["10.40.0.0/16"]
}

variable "workload_subnet_prefix" {
  description = "Subnet prefix for the lab VM."
  type        = string
  default     = "10.40.1.0/24"
}

variable "enable_vm_public_ip" {
  description = "Attach a public IP to the lab VM. Keep false unless you need direct RDP."
  type        = bool
  default     = false
}

variable "allowed_rdp_source_cidrs" {
  description = "CIDR ranges allowed to RDP when enable_vm_public_ip is true."
  type        = list(string)
  default     = []
}

variable "enable_vm_encryption_at_host" {
  description = "Enable encryption at host for the lab VM. Requires subscription feature registration."
  type        = bool
  default     = false
}

# -----------------------------------------------------------------------------
# Azure Files configuration
# -----------------------------------------------------------------------------

variable "file_share_name" {
  description = "Name of the Azure Files share to protect."
  type        = string
  default     = "backup-lab-share"
}

variable "file_share_quota_gb" {
  description = "Azure Files share quota in GB."
  type        = number
  default     = 10
}

variable "file_share_storage_replication_type" {
  description = "Storage account replication for the Azure Files test share."
  type        = string
  default     = "LRS"

  validation {
    condition     = contains(["LRS", "GRS", "RAGRS", "ZRS", "GZRS", "RAGZRS"], var.file_share_storage_replication_type)
    error_message = "file_share_storage_replication_type must be a valid Azure Storage replication type."
  }
}

# -----------------------------------------------------------------------------
# Monitoring configuration
# -----------------------------------------------------------------------------

variable "log_retention_days" {
  description = "Log Analytics retention in days."
  type        = number
  default     = 30
}

variable "log_daily_quota_gb" {
  description = "Log Analytics daily ingestion quota in GB."
  type        = number
  default     = 1
}

variable "alert_email" {
  description = "Email address for backup alerts. Leave null to create monitoring without an email receiver."
  type        = string
  default     = null
}
