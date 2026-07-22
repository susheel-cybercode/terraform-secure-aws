output "vpc_id" {
  description = "ID of the VPC"
  value       = aws_vpc.this.id
}

output "public_subnet_ids" {
  description = "IDs of the public subnets"
  value       = { for k, s in aws_subnet.public : k => s.id }
}

output "private_subnet_ids" {
  description = "IDs of the private subnets"
  value       = { for k, s in aws_subnet.private : k => s.id }
}

output "security_group_ids" {
  description = "Map of security group names to IDs"
  value = {
    default             = aws_security_group.default.id
    allow_https_inbound = aws_security_group.allow_https_inbound.id
    allow_ssh_admin     = aws_security_group.allow_ssh_admin.id
    alb                 = aws_security_group.alb.id
    app                 = aws_security_group.app.id
  }
}
