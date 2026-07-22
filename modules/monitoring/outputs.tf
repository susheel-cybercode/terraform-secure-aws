output "cloudtrail_arn" {
  description = "ARN of the CloudTrail trail"
  value       = try(aws_cloudtrail.this[0].arn, null)
}

output "cloudtrail_id" {
  description = "ID of the CloudTrail trail"
  value       = try(aws_cloudtrail.this[0].id, null)
}

output "guardduty_detector_id" {
  description = "ID of the GuardDuty detector"
  value       = try(aws_guardduty_detector.this[0].id, null)
}

output "sns_topic_arn" {
  description = "ARN of the SNS alert topic"
  value       = aws_sns_topic.alerts.arn
}

output "cloudtrail_bucket_id" {
  description = "ID of the CloudTrail S3 bucket"
  value       = aws_s3_bucket.cloudtrail.id
}
