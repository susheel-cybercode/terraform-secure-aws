variable "environment" {
  description = "Deployment environment"
  type        = string
}

variable "vpc_cidr" {
  description = "CIDR block for the VPC"
  type        = string
}

variable "allowed_admin_ips" {
  description = "List of CIDR blocks allowed for SSH administration"
  type        = list(string)
}
