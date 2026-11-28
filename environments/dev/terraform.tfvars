<<<<<<< HEAD
aws_region                    = "us-east-1"
environment                   = "dev"
vpc_cidr                      = "10.10.0.0/16"
public_subnet_cidr            = "10.10.1.0/24"
private_subnet_cidrs          = ["10.10.11.0/24", "10.10.12.0/24"]
availability_zones            = ["us-east-1a", "us-east-1b"]
ami_id                        = "ami-0ba6f88277b01a779"
instance_type                 = "t3.micro"
ssh_ingress_cidr              = ""
key_name                      = null
db_name                       = "appdb"
db_username                   = "appadmin"
db_instance_class             = "db.t3.micro"
db_allocated_storage          = 20
db_deletion_protection        = false
db_skip_final_snapshot        = true
=======
aws_region             = "us-east-1"
environment            = "dev"
vpc_cidr               = "10.10.0.0/16"
public_subnet_cidr     = "10.10.1.0/24"
private_subnet_cidrs   = ["10.10.11.0/24", "10.10.12.0/24"]
availability_zones     = ["us-east-1a", "us-east-1b"]
ami_id                 = "ami-0ba6f88277b01a779"
instance_type          = "t3.micro"
ssh_ingress_cidr       = ""
key_name               = null
db_name                = "appdb"
db_username            = "appadmin"
db_instance_class      = "db.t3.micro"
db_allocated_storage   = 20
db_deletion_protection = false
db_skip_final_snapshot = true
>>>>>>> c7a6601 (Added Terraform multi environment modules and workspace configuration)
