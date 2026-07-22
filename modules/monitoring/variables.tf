variable "environment" {
  description = "Deployment environment"
  type        = string
}

variable "enable_guardduty" {
  description = "Enable Amazon GuardDuty"
  type        = bool
  default     = true
}

variable "enable_cloudtrail" {
  description = "Enable AWS CloudTrail"
  type        = bool
  default     = true
}

variable "kms_key_id" {
  description = "KMS key ID for CloudTrail and GuardDuty encryption"
  type        = string
}

variable "kms_key_arn" {
  description = "KMS key ARN for CloudTrail and GuardDuty encryption"
  type        = string
}
