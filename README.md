# Terraform Multi-Environment Modules

This repository contains a reusable Terraform infrastructure project for AWS environments. It separates shared infrastructure code into modules and uses one Terraform root directory for each environment: `dev`, `qa`, and `prod`.

## What This Repository Creates

### VPC module

The `modules/vpc` module creates:

- A VPC
- A public subnet
- Two private subnets
- An Internet Gateway
- Public and private route tables
- Route table associations

The public subnet is used by the EC2 instance. The private subnets are used by the RDS database subnet group.

### EC2 module

The `modules/ec2` module creates:

- An EC2 security group
- One EC2 instance
- An encrypted root block device
- IMDSv2-required instance metadata settings
- Optional SSH ingress from a trusted CIDR

EC2 egress is unrestricted to allow the instance to receive software updates and make required network connections. SSH ingress remains disabled unless `ssh_ingress_cidr` contains a trusted CIDR.

### RDS module

The `modules/rds` module creates:

- A PostgreSQL RDS database instance
- A private DB subnet group
- A database security group
- Storage encryption
- Backup retention
- Optional final snapshots and deletion protection

The database is not publicly accessible. PostgreSQL access is limited to the EC2 module's security group.

## Repository Structure

```text
Terraform-multi-enviro-modules/
├── environments/
│   ├── dev/
│   │   ├── backend.tf
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   └── terraform.tfvars
│   ├── qa/
│   │   ├── backend.tf
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   └── terraform.tfvars
│   └── prod/
│       ├── backend.tf
│       ├── main.tf
│       ├── variables.tf
│       └── terraform.tfvars
├── modules/
│   ├── vpc/
│   ├── ec2/
│   └── rds/
└── README.md
```

Each environment has separate values and a separate Terraform state location. The environment `main.tf` files call the reusable VPC, EC2, and RDS modules.

## Prerequisites

Before applying the configuration, install:

- Terraform 1.10 or newer
- AWS CLI
- Git

Configure AWS credentials using environment variables, an AWS profile, IAM roles, or another supported AWS credential provider:

```bash
aws configure
aws sts get-caller-identity
```

The AWS credentials must permit EC2, VPC, S3, IAM, and RDS operations.

## Initial Configuration

### 1. Create an S3 state bucket

Create a private S3 bucket in `us-east-1`, enable encryption and versioning, and restrict public access.

```bash
aws s3api create-bucket --bucket YOUR-TERRAFORM-STATE-BUCKET --region us-east-1
aws s3api put-bucket-versioning --bucket YOUR-TERRAFORM-STATE-BUCKET --versioning-configuration Status=Enabled
aws s3api put-public-access-block --bucket YOUR-TERRAFORM-STATE-BUCKET --public-access-block-configuration BlockPublicAcls=true,IgnorePublicAcls=true,BlockPublicPolicy=true,RestrictPublicBuckets=true
```

Replace `REPLACE_WITH_TERRAFORM_STATE_BUCKET` in all `backend.tf` files with the bucket name.

### 2. Set a valid AMI

Replace `ami-REPLACE_WITH_VALID_AMI_ID` in the environment `.tfvars` files with an AMI available in the configured AWS region.

Find a valid Amazon Linux AMI, for example:

```bash
aws ec2 describe-images --owners amazon --filters "Name=name,Values=al2023-ami-2023*-x86_64" "Name=state,Values=available" --query 'Images | sort_by(@,&CreationDate) | [-1].ImageId' --output text
```

### 3. Set the database password safely

Do not add the password to `terraform.tfvars` or commit it to Git. Export it before every apply:

```bash
export TF_VAR_db_password='a-strong-password-minimum-8-characters'
```

For automation, use a CI/CD secret store or AWS Secrets Manager. Do not use shell history or source-control variables that expose the password.

### 4. Review environment values

The environment configuration includes:

- AWS region
- Environment name
- VPC and subnet CIDRs
- Availability zones
- EC2 AMI and instance type
- Database instance class and storage
- Optional SSH source CIDR
- Database deletion and snapshot settings

Keep CIDRs distinct if environments are intended to be connected through VPC peering or a transit network.

## Apply Resources

Run Terraform separately for each environment. This prevents one environment from accidentally changing another environment.

### Deploy development

```bash
cd environments/dev
terraform init
terraform fmt -check
terraform validate
terraform plan -out=dev.tfplan
terraform apply dev.tfplan
```

### Deploy QA

```bash
cd ../qa
terraform init
terraform fmt -check
terraform validate
terraform plan -out=qa.tfplan
terraform apply qa.tfplan
```

### Deploy production

Review the production plan carefully before applying it:

```bash
cd ../prod
terraform init
terraform fmt -check
terraform validate
terraform plan -out=prod.tfplan
terraform apply prod.tfplan
```

For production, the example settings enable RDS deletion protection and require a final snapshot. Set `db_final_snapshot_identifier` in `terraform.tfvars` to a unique and meaningful snapshot name before applying.

## Inspect Resources

After deployment, view Terraform outputs:

```bash
terraform output
terraform output db_endpoint
terraform output -json
```

Check AWS resources with:

```bash
aws ec2 describe-vpcs --filters "Name=tag:Environment,Values=dev" --query 'Vpcs[*].[VpcId,CidrBlock,State]' --output table
aws ec2 describe-instances --filters "Name=tag:Environment,Values=dev" --query 'Reservations[*].Instances[*].[InstanceId,State.Name,PublicIpAddress]' --output table
aws rds describe-db-instances --query 'DBInstances[*].[DBInstanceIdentifier,DBInstanceStatus,Endpoint.Address,PubliclyAccessible]' --output table
```

Adjust the environment filter for QA or production.

## Update an Environment

Change the appropriate `terraform.tfvars` or module code, then run:

```bash
terraform plan -out=update.tfplan
terraform apply update.tfplan
```

Inspect every resource change before applying, particularly network CIDRs, RDS instance classes, and RDS engine versions.

## Destroy an Environment

Destroying resources is permanent. Protect production state and verify the environment first.

```bash
terraform plan -destroy
terraform destroy
```

For the production example, RDS deletion protection must be disabled and the database password must still be supplied. Terraform will create a final snapshot when `db_skip_final_snapshot` is `false`.

## Security and Cost Notes

- These modules create billable AWS resources.
- Never commit database passwords or `.terraform/` directories.
- Never commit `.tfstate` or `.tfstate.backup` files.
- Add `.terraform.lock.hcl` to source control for reproducible provider versions.
- Use a private and encrypted S3 state bucket with versioning and access restrictions.
- Keep SSH ingress empty unless a trusted source CIDR is required.
- Restrict EC2 egress and RDS access further for production workloads.
- Review AWS pricing before enabling larger instances or Multi-AZ RDS.
