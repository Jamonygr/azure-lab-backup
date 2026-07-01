# =============================================================================
# CHEAP LAB PROFILE
# Lowest-cost profile for first deployment and review.
# =============================================================================

project     = "azbackup"
environment = "cheap"
location    = "West Europe"

deploy_lab_vm            = true
deploy_vm_backup         = true
deploy_file_share_backup = false
deploy_monitoring        = false
enable_backup_alerts     = false

enable_soft_delete          = true
enable_immutability         = false
enable_cross_region_restore = false
enable_resource_guard       = false
backup_storage_redundancy   = "LocallyRedundant"

backup_timezone          = "UTC"
backup_time              = "02:00"
daily_retention_days     = 7
weekly_retention_weeks   = 1
monthly_retention_months = 1

vm_size             = "Standard_B1s"
enable_vm_public_ip = false
