# =============================================================================
# RECOVERY SERVICES VAULT MODULE - VARIABLES
# =============================================================================

variable "vault_name" {
  description = "Recovery Services Vault name."
  type        = string
}

variable "location" {
  description = "Azure region."
  type        = string
}

variable "resource_group_name" {
  description = "Resource group name."
  type        = string
}

variable "sku" {
  description = "Recovery Services Vault SKU."
  type        = string
  default     = "Standard"
}

variable "storage_mode_type" {
  description = "Vault storage redundancy."
  type        = string
}

variable "immutability" {
  description = "Vault immutability state."
  type        = string
  default     = "Disabled"

  validation {
    condition     = contains(["Disabled", "Unlocked", "Locked"], var.immutability)
    error_message = "immutability must be Disabled, Unlocked, or Locked."
  }
}

variable "cross_region_restore_enabled" {
  description = "Enable Cross Region Restore."
  type        = bool
}

variable "public_network_access_enabled" {
  description = "Allow public network access to the Recovery Services Vault control plane. Keep true for a portable lab unless private access is added."
  type        = bool
  default     = true
}

variable "alerts_for_all_job_failures_enabled" {
  description = "Enable built-in Azure Monitor alerts for backup job failures."
  type        = bool
  default     = true
}

variable "alerts_for_critical_operation_failures_enabled" {
  description = "Enable built-in Azure Monitor alerts for critical operation failures."
  type        = bool
  default     = true
}

variable "tags" {
  description = "Resource tags."
  type        = map(string)
  default     = {}
}
