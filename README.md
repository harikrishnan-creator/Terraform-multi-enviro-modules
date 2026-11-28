# Terraform multi-environment modules

Reusable Terraform modules for deploying separate dev, QA, and production environments.

## Layout

- `environments/`: environment-specific Terraform roots and backend configuration.
- `modules/vpc`: VPC, public/private subnets, internet gateway, and routes.
- `modules/ec2`: EC2 instance and security group.
- `modules/rds`: private PostgreSQL RDS instance and subnet group.

## Before you deploy

1. Install Terraform 1.10+ and configure AWS credentials for the target account.
2. Create an S3 bucket for Terraform state in the region configured in each environment's `backend.tf`. Replace `REPLACE_WITH_TERRAFORM_STATE_BUCKET` with that bucket name. The bucket should have versioning and encryption enabled and tightly restricted access.
3. Set a valid, region-specific AMI ID in the environment's `terraform.tfvars`; the example value is intentionally a placeholder.
4. Review the network CIDRs, availability zones, instance sizes, and security settings.
5. Set the database password without committing it, for example with `TF_VAR_db_password` in your shell or CI secret store.

From an environment directory, run `terraform init`, `terraform plan`, and then `terraform apply` only after reviewing the plan. These modules provision billable AWS resources. The EC2 SSH ingress rule is omitted unless you set `ssh_ingress_cidr` to a trusted CIDR; do not use `0.0.0.0/0`. RDS is configured as private and is not publicly accessible.

The `prod` example enables deletion protection and requires a final snapshot identifier. Update `final_snapshot_identifier` to a unique value before production deployment. Never commit credentials or state files.
