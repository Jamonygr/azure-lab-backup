# =============================================================================
# VM BACKUP MODULE - VARIABLES
# =============================================================================

variable "policy_name" {
  description = "VM backup policy name."
  type        = string
}

variable "recovery_vault_name" {
  description = "Recovery Services Vault name."
  type        = string
}

variable "recovery_vault_resource_group_name" {
  description = "Recovery Services Vault resource group name."
  type        = string
}

variable "source_vm_id" {
  description = "Resource ID of the VM to protect."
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

variable "tags" {
  description = "Resource tags."
  type        = map(string)
  default     = {}
}

