variable "aws_region" {
  type = string
}

variable "environment" {
  type = string
}

variable "vpc_cidr" {
  type = string
}

variable "public_subnet_cidr" {
  type = string
}

variable "private_subnet_cidrs" {
  type = list(string)
}

variable "availability_zones" {
  type = list(string)
}

variable "ami_id" {
  type        = string
  description = "Valid AMI ID for aws_region."
}

variable "instance_type" {
  type = string
}

variable "ssh_ingress_cidr" {
  type        = string
  default     = ""
  description = "Trusted IPv4 CIDR allowed to SSH; empty disables SSH ingress."
}

variable "key_name" {
  type    = string
  default = null
}

variable "db_name" {
  type = string
}

variable "db_username" {
  type = string
}

variable "db_password" {
  type      = string
  sensitive = true
}

variable "db_instance_class" {
  type = string
}

variable "db_allocated_storage" {
  type = number
}

variable "db_deletion_protection" {
  type    = bool
  default = false
}

variable "db_skip_final_snapshot" {
  type    = bool
  default = true
}

variable "db_final_snapshot_identifier" {
  type    = string
  default = null
}
