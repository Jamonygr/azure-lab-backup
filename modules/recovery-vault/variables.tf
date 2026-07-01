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

variable "tags" {
  description = "Resource tags."
  type        = map(string)
  default     = {}
}
