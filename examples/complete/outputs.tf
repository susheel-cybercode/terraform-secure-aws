output "vpc_id" {
  description = "ID of the VPC"
  value       = module.networking.vpc_id
}

output "public_subnet_ids" {
  description = "IDs of the public subnets"
  value       = module.networking.public_subnet_ids
}

output "private_subnet_ids" {
  description = "IDs of the private subnets"
  value       = module.networking.private_subnet_ids
}

output "security_group_ids" {
  description = "Map of security group names to IDs"
  value       = module.networking.security_group_ids
}

output "cloudtrail_arn" {
  description = "ARN of the CloudTrail trail"
  value       = module.monitoring.cloudtrail_arn
}

output "guardduty_detector_id" {
  description = "ID of the GuardDuty detector"
  value       = module.monitoring.guardduty_detector_id
}

output "sns_topic_arn" {
  description = "ARN of the SNS alert topic"
  value       = module.monitoring.sns_topic_arn
}

output "kms_key_arn" {
  description = "ARN of the KMS key"
  value       = module.security.kms_key_arn
}

output "private_bucket_arn" {
  description = "ARN of the private S3 bucket"
  value       = module.security.private_bucket_arn
}
