# Security And Ransomware Resilience

This lab is built to teach the layered controls that make backup data harder to delete, tamper with, or ignore during an incident.

## Controls In This Lab

| Control | Lab implementation | Teaching point |
|---------|--------------------|----------------|
| Soft delete | Required by `enable_soft_delete = true` validation | Deleted backup items should remain recoverable during the soft-delete window. |
| Immutability | Optional `enable_immutability`, enabled in the security profile | Use unlocked immutability for labs; be deliberate before locking in production. |
| Cross Region Restore | Optional `enable_cross_region_restore`, enabled only with GRS | Lets teams practice secondary-region restore scenarios without waiting for a declared outage. |
| Resource Guard | Optional `enable_resource_guard`, enabled in the security profile | Demonstrates multi-user authorization for critical backup operations. |
| Monitoring | Log Analytics diagnostics plus Azure Monitor alerts | Failed jobs and critical operation issues should be visible outside the vault blade. |
| Least exposure | No VM public IP by default | Backup labs do not need broad inbound management access. |

## Resource Guard Notes

The security profile creates a Resource Guard in `rg-backup-guard-<env>-<region>` and associates it with the Recovery Services Vault. This is useful for learning the MUA flow and seeing how a protected critical operation changes.

For production, place Resource Guard in a separate subscription or tenant controlled by a different admin group. A same-subscription Resource Guard proves the mechanics, but it does not provide the same separation of duties.

## Drill: Protected Delete Discussion

1. Deploy the security profile.
2. Confirm `resource_guard_id` is populated in Terraform outputs.
3. In the Azure portal, review the vault association with Resource Guard.
4. Discuss which operators should be allowed to approve critical operations.
5. Do not lock immutability in the lab unless the environment is intentionally disposable.

## Incident Conversation Starters

- Who can disable protection and delete backup data?
- Who receives failed-backup alerts?
- How quickly would the team notice a stopped backup policy?
- Which recovery points are good enough for audit evidence?
- What recovery drill proves the workload owner can actually use the backup?

## References

- [Azure Backup security overview](https://learn.microsoft.com/en-us/azure/backup/security-overview)
- [Multi-user authorization with Resource Guard](https://learn.microsoft.com/en-us/azure/backup/multi-user-authorization-concept)
- [Configure multi-user authorization](https://learn.microsoft.com/en-us/azure/backup/multi-user-authorization)
- [Configure enhanced soft delete](https://learn.microsoft.com/en-us/azure/backup/backup-azure-enhanced-soft-delete-configure-manage)

