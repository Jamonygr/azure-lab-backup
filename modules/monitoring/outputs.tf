# =============================================================================
# BACKUP MONITORING MODULE - OUTPUTS
# =============================================================================

output "log_analytics_workspace_id" {
  description = "Log Analytics workspace ID."
  value       = azurerm_log_analytics_workspace.this.id
}

output "log_analytics_workspace_name" {
  description = "Log Analytics workspace name."
  value       = azurerm_log_analytics_workspace.this.name
}

output "diagnostic_setting_id" {
  description = "Recovery Services Vault diagnostic setting ID."
  value       = azurerm_monitor_diagnostic_setting.vault.id
}

output "action_group_id" {
  description = "Action group ID."
  value       = var.enable_alerts ? azurerm_monitor_action_group.this[0].id : null
}

output "backup_failure_alert_id" {
  description = "Backup failure scheduled query alert ID."
  value       = var.enable_alerts ? azurerm_monitor_scheduled_query_rules_alert_v2.backup_failures[0].id : null
}

