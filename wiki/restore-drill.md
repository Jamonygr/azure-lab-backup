# Restore Drill Guide

Use this guide after a successful `terraform apply` to prove that the backup design is recoverable, not just deployable.

## VM Restore Drill

1. Open the Recovery Services Vault deployed by Terraform.
2. Go to Backup items > Azure Virtual Machine.
3. Confirm the lab VM appears as a protected item.
4. Trigger an on-demand backup if no recovery point exists yet.
5. Wait for the backup job to complete.
6. Open the backup item and choose Restore VM or File Recovery.
7. For a low-risk lab drill, prefer File Recovery first so you can validate recovery without replacing infrastructure.
8. Record the recovery point timestamp and restore job result.

## Azure Files Restore Drill

1. Open the Recovery Services Vault.
2. Go to Backup items > Azure Storage.
3. Confirm the file share appears as a protected item.
4. Upload a small test file to the share.
5. Trigger an on-demand backup if needed.
6. Delete or rename the test file.
7. Restore the file or share content from the latest recovery point.
8. Confirm the restored file content matches the original.

## Monitoring Drill

1. Open the Log Analytics workspace.
2. Confirm the Recovery Services Vault diagnostic setting is sending logs.
3. Review the scheduled query alert created by Terraform.
4. Confirm the Action Group has the expected email receiver when `alert_email` is set.

## Security Control Drill

Use this section with `environments/security.tfvars`.

1. Open the Recovery Services Vault properties and confirm backup storage redundancy is geo-redundant.
2. Confirm Cross Region Restore is enabled.
3. Confirm immutability is enabled in unlocked mode.
4. Review the associated Resource Guard and identify which critical operations require authorization.
5. Discuss where the Resource Guard would live in a production separation-of-duties design.

## Evidence To Capture

| Evidence | Where to find it |
|----------|------------------|
| Vault name and resource group | Terraform output |
| Backup policy names | Vault > Backup policies |
| Protected VM item | Vault > Backup items |
| Protected file share item | Vault > Backup items |
| Backup job status | Vault > Backup jobs |
| Diagnostic setting | Vault > Diagnostic settings |
| Alert rule | Azure Monitor > Alerts > Alert rules |
| Cross Region Restore setting | Vault > Properties > Backup Configuration |
| Immutability setting | Vault > Properties > Security Settings |
| Resource Guard association | Vault > Properties > Multi-user authorization |
