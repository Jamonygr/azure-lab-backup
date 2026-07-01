# =============================================================================
# VM BACKUP MODULE - OUTPUTS
# =============================================================================

output "policy_id" {
  description = "VM backup policy ID."
  value       = azurerm_backup_policy_vm.this.id
}

output "policy_name" {
  description = "VM backup policy name."
  value       = azurerm_backup_policy_vm.this.name
}

output "protected_vm_id" {
  description = "Protected VM backup item ID."
  value       = azurerm_backup_protected_vm.this.id
}

