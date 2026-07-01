# =============================================================================
# RECOVERY SERVICES VAULT MODULE
# =============================================================================

resource "azurerm_recovery_services_vault" "this" {
  name                = var.vault_name
  location            = var.location
  resource_group_name = var.resource_group_name
  sku                 = var.sku

  storage_mode_type             = var.storage_mode_type
  immutability                  = var.immutability
  cross_region_restore_enabled  = var.cross_region_restore_enabled
  public_network_access_enabled = var.public_network_access_enabled

  monitoring {
    alerts_for_all_job_failures_enabled            = var.alerts_for_all_job_failures_enabled
    alerts_for_critical_operation_failures_enabled = var.alerts_for_critical_operation_failures_enabled
  }

  tags = var.tags
}
