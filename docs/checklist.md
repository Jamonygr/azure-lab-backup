# Lab Quality Checklist

Use this checklist before presenting or publishing updates to the lab.

## Terraform

- `terraform fmt -check -recursive`
- `terraform init -backend=false`
- `terraform validate`
- `terraform plan -var-file="environments/cheap-lab.tfvars"`
- `terraform plan -var-file="environments/lab.tfvars"`
- `terraform plan -var-file="environments/security.tfvars"`

## Documentation

- README explains what the lab teaches in the first screen.
- Architecture doc maps resources to learning objectives.
- Restore drill has evidence to capture.
- Security doc explains soft delete, immutability, Cross Region Restore, and Resource Guard tradeoffs.
- Monitoring doc includes usable KQL.

## Demo Readiness

- Azure subscription quota supports the selected VM size.
- `az login` points to the intended subscription.
- `alert_email` is either null or a real mailbox for the session.
- RDP is disabled unless a narrow source CIDR is configured.
- Teardown path is understood before enabling stronger security features.

