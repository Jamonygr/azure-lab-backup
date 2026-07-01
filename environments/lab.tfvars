# =============================================================================
# FULL LAB PROFILE
# VM backup, Azure Files backup, monitoring, and practical retention.
# =============================================================================

project     = "azbackup"
environment = "lab"
location    = "West Europe"

deploy_lab_vm            = true
deploy_vm_backup         = true
deploy_file_share_backup = true
deploy_monitoring        = true
enable_backup_alerts     = true

enable_soft_delete          = true
enable_immutability         = false
enable_cross_region_restore = false
enable_resource_guard       = false
backup_storage_redundancy   = "LocallyRedundant"

backup_timezone          = "UTC"
backup_time              = "02:00"
daily_retention_days     = 14
weekly_retention_weeks   = 4
monthly_retention_months = 6

vm_size                             = "Standard_B2s"
enable_vm_public_ip                 = false
file_share_quota_gb                 = 25
file_share_storage_replication_type = "LRS"

log_retention_days = 30
log_daily_quota_gb = 1
