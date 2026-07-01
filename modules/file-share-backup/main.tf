# =============================================================================
# AZURE FILES BACKUP MODULE
# =============================================================================

resource "azurerm_storage_account" "this" {
  name                            = var.storage_account_name
  location                        = var.location
  resource_group_name             = var.resource_group_name
  account_tier                    = "Standard"
  account_replication_type        = var.storage_replication_type
  min_tls_version                 = "TLS1_2"
  allow_nested_items_to_be_public = false
  shared_access_key_enabled       = true
  tags                            = var.tags
}

resource "azurerm_storage_share" "this" {
  name               = var.file_share_name
  storage_account_id = azurerm_storage_account.this.id
  quota              = var.file_share_quota_gb
}

# Azure Backup can hold a short-lived delete lock on the storage account after
# file-share protection is removed. This keeps one-pass lab destroys reliable.
resource "time_sleep" "wait_after_file_share_unprotection" {
  depends_on       = [azurerm_storage_share.this]
  destroy_duration = var.post_unprotect_destroy_wait
}

resource "azurerm_backup_container_storage_account" "this" {
  resource_group_name = var.recovery_vault_resource_group_name
  recovery_vault_name = var.recovery_vault_name
  storage_account_id  = azurerm_storage_account.this.id
}

resource "azurerm_backup_policy_file_share" "this" {
  name                = var.policy_name
  resource_group_name = var.recovery_vault_resource_group_name
  recovery_vault_name = var.recovery_vault_name
  timezone            = var.timezone

  backup {
    frequency = "Daily"
    time      = var.backup_time
  }

  retention_daily {
    count = var.daily_retention_days
  }

  retention_weekly {
    count    = var.weekly_retention_weeks
    weekdays = ["Sunday"]
  }

  retention_monthly {
    count    = var.monthly_retention_months
    weekdays = ["Sunday"]
    weeks    = ["First"]
  }
}

resource "azurerm_backup_protected_file_share" "this" {
  depends_on = [time_sleep.wait_after_file_share_unprotection]

  resource_group_name       = var.recovery_vault_resource_group_name
  recovery_vault_name       = var.recovery_vault_name
  source_storage_account_id = azurerm_backup_container_storage_account.this.storage_account_id
  source_file_share_name    = azurerm_storage_share.this.name
  backup_policy_id          = azurerm_backup_policy_file_share.this.id
}
