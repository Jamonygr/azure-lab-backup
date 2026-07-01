# =============================================================================
# BACKUP MONITORING MODULE
# Log Analytics | Diagnostics | Action Group | Failed-job alert hook
# =============================================================================

resource "azurerm_log_analytics_workspace" "this" {
  name                = "law-backup-${var.environment}-${var.location_short}"
  location            = var.location
  resource_group_name = var.resource_group_name
  sku                 = "PerGB2018"
  retention_in_days   = var.log_retention_days
  daily_quota_gb      = var.log_daily_quota_gb
  tags                = var.tags
}

resource "azurerm_monitor_diagnostic_setting" "vault" {
  name                       = "diag-${var.recovery_vault_name}"
  target_resource_id         = var.recovery_vault_id
  log_analytics_workspace_id = azurerm_log_analytics_workspace.this.id

  dynamic "enabled_log" {
    for_each = toset(var.vault_log_categories)

    content {
      category = enabled_log.value
    }
  }

  enabled_metric {
    category = "AllMetrics"
  }
}

resource "azurerm_monitor_action_group" "this" {
  count = var.enable_alerts ? 1 : 0

  name                = "ag-backup-${var.environment}-${var.location_short}"
  resource_group_name = var.resource_group_name
  short_name          = "bkalerts"
  enabled             = true
  tags                = var.tags

  dynamic "email_receiver" {
    for_each = var.alert_email == null ? [] : [var.alert_email]

    content {
      name                    = "backup-admin"
      email_address           = email_receiver.value
      use_common_alert_schema = true
    }
  }
}

resource "azurerm_monitor_scheduled_query_rules_alert_v2" "backup_failures" {
  count = var.enable_alerts ? 1 : 0

  name                 = "alert-backup-job-failures-${var.environment}-${var.location_short}"
  resource_group_name  = var.resource_group_name
  location             = var.location
  scopes               = [azurerm_log_analytics_workspace.this.id]
  description          = "Alert when Azure Backup job logs show failures."
  enabled              = true
  severity             = 2
  evaluation_frequency = "PT15M"
  window_duration      = "PT15M"
  tags                 = var.tags

  criteria {
    query = <<-KQL
      AzureDiagnostics
      | where Category in ("AddonAzureBackupJobs", "AzureBackupReport")
      | extend Operation = tostring(column_ifexists("OperationName", ""))
      | extend JobOperation = tostring(column_ifexists("JobOperation_s", ""))
      | extend JobStatus = tostring(column_ifexists("JobStatus_s", ""))
      | extend Status = tostring(column_ifexists("Status_s", ""))
      | where Operation has "Job" or JobOperation has "Backup"
      | where JobStatus in ("Failed", "CompletedWithWarnings") or Status in ("Failed", "CompletedWithWarnings")
    KQL

    time_aggregation_method = "Count"
    operator                = "GreaterThan"
    threshold               = 0
  }

  action {
    action_groups = [azurerm_monitor_action_group.this[0].id]
  }
}
