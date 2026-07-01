# Monitoring And KQL

The monitoring profile sends Recovery Services Vault diagnostics to Log Analytics. Use these queries after a deployment has produced backup activity.

## Backup Job Failures

```kusto
AzureDiagnostics
| where Category in ("AddonAzureBackupJobs", "AzureBackupReport")
| extend JobStatus = tostring(column_ifexists("JobStatus_s", ""))
| extend Status = tostring(column_ifexists("Status_s", ""))
| where JobStatus in ("Failed", "CompletedWithWarnings") or Status in ("Failed", "CompletedWithWarnings")
| project TimeGenerated, Resource, Category, JobStatus, Status, OperationName
| order by TimeGenerated desc
```

## Backup Job Trend

```kusto
AzureDiagnostics
| where Category in ("AddonAzureBackupJobs", "AzureBackupReport")
| summarize Jobs = count() by bin(TimeGenerated, 1h), Category
| order by TimeGenerated desc
```

## Protected Instance Inventory

```kusto
AzureDiagnostics
| where Category == "AddonAzureBackupProtectedInstance"
| summarize LastSeen = max(TimeGenerated) by Resource, ProtectedInstance = tostring(column_ifexists("ProtectedItemUniqueId_s", ""))
| order by LastSeen desc
```

## Alerting Story

The lab uses two alerting paths:

- Built-in Azure Monitor alerts on the Recovery Services Vault for job and critical-operation failures.
- A scheduled-query alert over Log Analytics when `deploy_monitoring` and `enable_backup_alerts` are both true.

The scheduled-query alert is intentionally simple so learners can inspect and tune it. In a production design, route alerts into an enterprise action group, ITSM connector, or incident process.

## References

- [Azure Backup monitoring and alerts overview](https://learn.microsoft.com/en-us/azure/backup/monitoring-and-alerts-overview)
- [Monitor Azure Backup with Azure Monitor logs](https://learn.microsoft.com/en-us/azure/backup/backup-azure-monitoring-use-azuremonitor)
- [Manage Azure Monitor alerts for Azure Backup](https://learn.microsoft.com/en-us/azure/backup/backup-azure-monitoring-alerts)

