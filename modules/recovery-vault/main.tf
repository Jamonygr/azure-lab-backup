# =============================================================================
# RECOVERY SERVICES VAULT MODULE
# =============================================================================

resource "azurerm_recovery_services_vault" "this" {
  name                = var.vault_name
  location            = var.location
  resource_group_name = var.resource_group_name
  sku                 = var.sku

  storage_mode_type            = var.storage_mode_type
  immutability                 = var.immutability
  cross_region_restore_enabled = var.cross_region_restore_enabled

  tags = var.tags
}
