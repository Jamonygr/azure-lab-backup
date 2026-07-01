# =============================================================================
# AZURE BACKUP LAB - OUTPUTS
# =============================================================================

output "recovery_services_vault_id" {
  description = "Recovery Services Vault resource ID."
  value       = module.recovery_vault.vault_id
}

output "recovery_services_vault_name" {
  description = "Recovery Services Vault name."
  value       = module.recovery_vault.vault_name
}

output "lab_vm_id" {
  description = "Lab VM resource ID."
  value       = var.deploy_lab_vm ? module.lab_vm[0].vm_id : null
}

output "lab_vm_private_ip" {
  description = "Lab VM private IP address."
  value       = var.deploy_lab_vm ? module.lab_vm[0].private_ip_address : null
}

output "lab_vm_public_ip" {
  description = "Lab VM public IP address when enabled."
  value       = var.deploy_lab_vm ? module.lab_vm[0].public_ip_address : null
}

output "vm_backup_policy_id" {
  description = "VM backup policy ID."
  value       = var.deploy_vm_backup && var.deploy_lab_vm ? module.vm_backup[0].policy_id : null
}

output "protected_vm_id" {
  description = "Protected VM backup item ID."
  value       = var.deploy_vm_backup && var.deploy_lab_vm ? module.vm_backup[0].protected_vm_id : null
}

output "file_share_backup_policy_id" {
  description = "Azure Files backup policy ID."
  value       = var.deploy_file_share_backup ? module.file_share_backup[0].policy_id : null
}

output "protected_file_share_id" {
  description = "Protected Azure Files backup item ID."
  value       = var.deploy_file_share_backup ? module.file_share_backup[0].protected_file_share_id : null
}

output "file_share_storage_account_name" {
  description = "Storage account name for the protected Azure Files share."
  value       = var.deploy_file_share_backup ? module.file_share_backup[0].storage_account_name : null
}

output "log_analytics_workspace_id" {
  description = "Log Analytics workspace ID when monitoring is enabled."
  value       = var.deploy_monitoring ? module.monitoring[0].log_analytics_workspace_id : null
}

output "resource_guard_id" {
  description = "Resource Guard ID when multi-user authorization demo is enabled."
  value       = var.enable_resource_guard ? azurerm_data_protection_resource_guard.this[0].id : null
}

output "resource_guard_name" {
  description = "Resource Guard name when multi-user authorization demo is enabled."
  value       = var.enable_resource_guard ? azurerm_data_protection_resource_guard.this[0].name : null
}

output "backup_lab_summary" {
  description = "Quick summary of the deployed backup lab."
  value       = <<-EOT
    Azure Backup Lab
    Recovery vault: ${module.recovery_vault.vault_name}
    VM backup:      ${var.deploy_vm_backup && var.deploy_lab_vm ? "enabled" : "disabled"}
    Files backup:   ${var.deploy_file_share_backup ? "enabled" : "disabled"}
    Monitoring:     ${var.deploy_monitoring ? "enabled" : "disabled"}
    Resource Guard: ${var.enable_resource_guard ? "enabled" : "disabled"}
  EOT
}
