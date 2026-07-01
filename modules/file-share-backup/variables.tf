# =============================================================================
# AZURE FILES BACKUP MODULE - VARIABLES
# =============================================================================

variable "environment" {
  description = "Environment name."
  type        = string
}

variable "location" {
  description = "Azure region."
  type        = string
}

variable "location_short" {
  description = "Short Azure region code."
  type        = string
}

variable "resource_group_name" {
  description = "Resource group for the storage account."
  type        = string
}

variable "tags" {
  description = "Resource tags."
  type        = map(string)
  default     = {}
}

variable "storage_account_name" {
  description = "Storage account name."
  type        = string
}

variable "storage_replication_type" {
  description = "Storage replication type."
  type        = string
}

variable "file_share_name" {
  description = "Azure Files share name."
  type        = string
}

variable "file_share_quota_gb" {
  description = "File share quota in GB."
  type        = number
}

variable "recovery_vault_name" {
  description = "Recovery Services Vault name."
  type        = string
}

variable "recovery_vault_resource_group_name" {
  description = "Recovery Services Vault resource group name."
  type        = string
}

variable "policy_name" {
  description = "Azure Files backup policy name."
  type        = string
}

variable "timezone" {
  description = "Backup policy timezone."
  type        = string
}

variable "backup_time" {
  description = "Daily backup time."
  type        = string
}

variable "daily_retention_days" {
  description = "Daily retention count."
  type        = number
}

variable "weekly_retention_weeks" {
  description = "Weekly retention count."
  type        = number
}

variable "monthly_retention_months" {
  description = "Monthly retention count."
  type        = number
}

variable "post_unprotect_destroy_wait" {
  description = "Wait time during destroy after Azure Files backup protection is removed, allowing Azure Backup storage locks to clear."
  type        = string
  default     = "90s"
}
