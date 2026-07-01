# =============================================================================
# AZURE FILES BACKUP MODULE - OUTPUTS
# =============================================================================

output "storage_account_id" {
  description = "Storage account resource ID."
  value       = azurerm_storage_account.this.id
}

output "storage_account_name" {
  description = "Storage account name."
  value       = azurerm_storage_account.this.name
}

output "file_share_name" {
  description = "Azure Files share name."
  value       = azurerm_storage_share.this.name
}

output "backup_container_id" {
  description = "Backup container resource ID."
  value       = azurerm_backup_container_storage_account.this.id
}

output "policy_id" {
  description = "Azure Files backup policy ID."
  value       = azurerm_backup_policy_file_share.this.id
}

output "protected_file_share_id" {
  description = "Protected Azure Files share backup item ID."
  value       = azurerm_backup_protected_file_share.this.id
}

