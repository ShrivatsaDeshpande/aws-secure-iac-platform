variable "aws_region" {
  description = "AWS region to deploy into"
  type        = string
  default     = "eu-west-2"
}

variable "project_name" {
  description = "Prefix for resource names"
  type        = string
  default     = "secure-iac-platform"
}

variable "allowed_ssh_cidr" {
  description = "CIDR range allowed to SSH to EC2 instance"
  type        = string
  # Use a non-public example; override in terraform.tfvars
  default = "192.0.2.0/24"
}

variable "instance_type" {
  description = "EC2 instance type for the app server"
  type        = string
  default     = "t3.micro"
}

variable "public_key_path" {
  description = "Path to your public SSH key to access the instance"
  type        = string
  default     = "~/.ssh/id_rsa.pub"
}
