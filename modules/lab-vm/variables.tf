# =============================================================================
# LAB VM MODULE - VARIABLES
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
  description = "Resource group name."
  type        = string
}

variable "tags" {
  description = "Resource tags."
  type        = map(string)
  default     = {}
}

variable "vm_name" {
  description = "Virtual machine name."
  type        = string
}

variable "vm_size" {
  description = "Virtual machine size."
  type        = string
}

variable "admin_username" {
  description = "Local admin username."
  type        = string
}

variable "admin_password" {
  description = "Local admin password."
  type        = string
  sensitive   = true
}

variable "address_space" {
  description = "VNet address space."
  type        = list(string)
}

variable "subnet_prefix" {
  description = "Subnet prefix."
  type        = string
}

variable "enable_public_ip" {
  description = "Create and attach a public IP."
  type        = bool
}

variable "allowed_rdp_source_cidrs" {
  description = "Trusted source CIDRs for RDP."
  type        = list(string)
  default     = []
}

variable "encryption_at_host" {
  description = "Enable VM encryption at host."
  type        = bool
  default     = false
}

