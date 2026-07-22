output "private_bucket_id" {
  description = "ID of the private S3 bucket"
  value       = aws_s3_bucket.private.id
}

output "private_bucket_arn" {
  description = "ARN of the private S3 bucket"
  value       = aws_s3_bucket.private.arn
}

output "kms_key_id" {
  description = "ID of the KMS key"
  value       = aws_kms_key.s3_cloudtrail.key_id
}

output "kms_key_arn" {
  description = "ARN of the KMS key"
  value       = aws_kms_key.s3_cloudtrail.arn
}

output "ec2_ssm_role_arn" {
  description = "ARN of the EC2 SSM role"
  value       = aws_iam_role.ec2_ssm.arn
}

output "least_privilege_policy_arn" {
  description = "ARN of the least-privilege example policy"
  value       = aws_iam_policy.least_privilege_example.arn
}
