# =============================================================================
# RECOVERY SERVICES VAULT MODULE - OUTPUTS
# =============================================================================

output "vault_id" {
  description = "Recovery Services Vault resource ID."
  value       = azurerm_recovery_services_vault.this.id
}

output "vault_name" {
  description = "Recovery Services Vault name."
  value       = azurerm_recovery_services_vault.this.name
}

output "vault_resource_group_name" {
  description = "Recovery Services Vault resource group name."
  value       = azurerm_recovery_services_vault.this.resource_group_name
}

