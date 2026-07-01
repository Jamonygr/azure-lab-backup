# =============================================================================
# BACKUP MONITORING MODULE - VARIABLES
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
  description = "Monitoring resource group name."
  type        = string
}

variable "tags" {
  description = "Resource tags."
  type        = map(string)
  default     = {}
}

variable "recovery_vault_id" {
  description = "Recovery Services Vault resource ID."
  type        = string
}

variable "recovery_vault_name" {
  description = "Recovery Services Vault name."
  type        = string
}

variable "log_retention_days" {
  description = "Log Analytics retention in days."
  type        = number
}

variable "log_daily_quota_gb" {
  description = "Log Analytics daily quota in GB."
  type        = number
}

variable "alert_email" {
  description = "Email address for alert notifications."
  type        = string
  default     = null
}

variable "enable_alerts" {
  description = "Enable backup alert resources."
  type        = bool
}

variable "vault_log_categories" {
  description = "Recovery Services Vault diagnostic log categories."
  type        = list(string)
  default = [
    "AddonAzureBackupAlerts",
    "AddonAzureBackupJobs",
    "AddonAzureBackupPolicy",
    "AddonAzureBackupProtectedInstance",
    "AddonAzureBackupStorage",
    "AzureBackupReport"
  ]
}

