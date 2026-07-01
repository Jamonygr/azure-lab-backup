# Facilitator Guide

Use this guide to run the lab as a Microsoft community session, internal enablement workshop, or MVP-style demo.

## Suggested 90-Minute Flow

| Time | Segment | Outcome |
|------|---------|---------|
| 0-10 min | Problem framing | Explain why backup is a security control, not just an operations task. |
| 10-25 min | Terraform walkthrough | Show modules, profiles, and the master control panel. |
| 25-40 min | Deploy cheap or lab profile | Prove the lab can deploy with a small blast radius. |
| 40-55 min | Vault and policy tour | Inspect vault redundancy, policies, protected items, and retention. |
| 55-70 min | Restore drill | Walk through `docs/restore-drill.md` and capture evidence. |
| 70-82 min | Security profile discussion | Cover immutability, Cross Region Restore, Resource Guard, and separation of duties. |
| 82-90 min | Monitoring wrap-up | Run one KQL query and explain alert routing options. |

## Demo Commands

```powershell
terraform init
terraform plan -var-file="environments/cheap-lab.tfvars"
terraform apply -var-file="environments/cheap-lab.tfvars"
terraform output
```

For the security story:

```powershell
terraform plan -var-file="environments/security.tfvars"
```

## MVP-Grade Talking Points

- Backups are part of Zero Trust operations because recovery capability must survive compromised administrators.
- A restore drill is stronger evidence than a green backup job.
- GRS and Cross Region Restore answer different questions: durability versus self-service secondary-region restore.
- Resource Guard is most valuable when its approval boundary is separate from the vault operators.
- Monitoring should be centralized; do not make teams open every vault to find failed jobs.

## Teardown

```powershell
terraform destroy -var-file="environments/cheap-lab.tfvars"
```

If the security profile was applied, confirm the operator still has Resource Guard permissions before destroying the lab.

