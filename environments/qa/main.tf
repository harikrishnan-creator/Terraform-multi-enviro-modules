module "vpc" {
  source               = "../../modules/vpc"
  name                 = var.environment
  vpc_cidr             = var.vpc_cidr
  public_subnet_cidr   = var.public_subnet_cidr
  private_subnet_cidrs = var.private_subnet_cidrs
  availability_zones   = var.availability_zones
}

module "ec2" {
  source            = "../../modules/ec2"
  name              = var.environment
  ami_id            = var.ami_id
  instance_type     = var.instance_type
  subnet_id         = module.vpc.public_subnet_id
  vpc_id            = module.vpc.vpc_id
  ssh_ingress_cidr  = var.ssh_ingress_cidr
  key_name          = var.key_name
}

module "rds" {
  source                     = "../../modules/rds"
  name                       = var.environment
  vpc_id                     = module.vpc.vpc_id
  private_subnet_ids         = module.vpc.private_subnet_ids
  source_security_group_id   = module.ec2.security_group_id
  db_name                    = var.db_name
  db_username                = var.db_username
  db_password                = var.db_password
  db_instance_class          = var.db_instance_class
  db_allocated_storage       = var.db_allocated_storage
  deletion_protection        = var.db_deletion_protection
  skip_final_snapshot        = var.db_skip_final_snapshot
  final_snapshot_identifier = var.db_final_snapshot_identifier
}
