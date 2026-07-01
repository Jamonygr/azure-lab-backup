# =============================================================================
# SECURITY PROFILE
# Stronger backup posture for ransomware-resilience discussion and audit demos.
# =============================================================================

project     = "azbackup"
environment = "sec"
location    = "West Europe"

deploy_lab_vm            = true
deploy_vm_backup         = true
deploy_file_share_backup = true
deploy_monitoring        = true
enable_backup_alerts     = true

enable_soft_delete          = true
enable_immutability         = true
enable_cross_region_restore = true
enable_resource_guard       = true
backup_storage_redundancy   = "GeoRedundant"

backup_timezone          = "UTC"
backup_time              = "02:00"
daily_retention_days     = 30
weekly_retention_weeks   = 8
monthly_retention_months = 12

vm_size                             = "Standard_B2s"
enable_vm_public_ip                 = false
enable_vm_encryption_at_host        = false
file_share_quota_gb                 = 50
file_share_storage_replication_type = "LRS"

log_retention_days = 90
log_daily_quota_gb = 1
