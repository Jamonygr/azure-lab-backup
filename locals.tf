# =============================================================================
# LOCAL VALUES
# =============================================================================

locals {
  environment = var.environment
  project     = var.project

  location_short_map = {
    "westeurope"         = "weu"
    "northeurope"        = "neu"
    "eastus"             = "eus"
    "eastus2"            = "eus2"
    "westus"             = "wus"
    "westus2"            = "wus2"
    "centralus"          = "cus"
    "uksouth"            = "uks"
    "ukwest"             = "ukw"
    "germanywestcentral" = "gwc"
  }

  normalized_location = lower(replace(var.location, " ", ""))
  location_short      = lookup(local.location_short_map, local.normalized_location, substr(local.normalized_location, 0, 4))

  resource_suffix = random_string.suffix.result

  common_tags = merge(
    {
      Environment = var.environment
      Project     = var.project
      ManagedBy   = "Terraform"
      Purpose     = "Azure Backup Lab"
      Owner       = var.owner
      CostCenter  = "Learning"
      Repository  = var.repository_url
    },
    var.extra_tags
  )

  effective_admin_password = coalesce(var.admin_password, random_password.admin_password.result)

  workload_resource_group_name = (
    var.deploy_lab_vm || var.deploy_file_share_backup
    ? azurerm_resource_group.workload[0].name
    : azurerm_resource_group.backup.name
  )

  backup_vault_immutability = var.enable_immutability ? "Unlocked" : "Disabled"

  storage_account_name = substr(
    replace(lower("st${var.project}${var.environment}${local.location_short}${local.resource_suffix}"), "-", ""),
    0,
    24
  )
}

