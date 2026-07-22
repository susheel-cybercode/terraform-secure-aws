locals {
  trail_name = "${var.environment}-cloudtrail"
}

# ---------------------------------------------------------------------------
# CloudTrail
# ---------------------------------------------------------------------------
resource "aws_s3_bucket" "cloudtrail" {
  bucket_prefix = "${var.environment}-cloudtrail-"

  tags = {
    Name = "${var.environment}-cloudtrail-bucket"
  }
}

resource "aws_s3_bucket_public_access_block" "cloudtrail" {
  bucket = aws_s3_bucket.cloudtrail.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_versioning" "cloudtrail" {
  bucket = aws_s3_bucket.cloudtrail.id
  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "cloudtrail" {
  bucket = aws_s3_bucket.cloudtrail.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "aws:kms"
      kms_master_key_id = var.kms_key_arn
    }
  }
}

data "aws_iam_policy_document" "cloudtrail_bucket_policy" {
  statement {
    sid    = "AWSCloudTrailAclCheck"
    effect = "Allow"
    principals {
      type        = "Service"
      identifiers = ["cloudtrail.amazonaws.com"]
    }
    actions   = ["s3:GetBucketAcl"]
    resources = [aws_s3_bucket.cloudtrail.arn]
  }

  statement {
    sid    = "AWSCloudTrailWrite"
    effect = "Allow"
    principals {
      type        = "Service"
      identifiers = ["cloudtrail.amazonaws.com"]
    }
    actions   = ["s3:PutObject"]
    resources = ["${aws_s3_bucket.cloudtrail.arn}/AWSLogs/*"]
    condition {
      test     = "StringEquals"
      variable = "s3:x-amz-acl"
      values   = ["bucket-owner-full-control"]
    }
  }
}

resource "aws_s3_bucket_policy" "cloudtrail" {
  bucket = aws_s3_bucket.cloudtrail.id
  policy = data.aws_iam_policy_document.cloudtrail_bucket_policy.json
}

resource "aws_cloudwatch_log_group" "cloudtrail" {
  name              = "/aws/cloudtrail/${local.trail_name}"
  retention_in_days = 365

  tags = {
    Name = "${var.environment}-cloudtrail-log-group"
  }
}

resource "aws_iam_role" "cloudtrail_cloudwatch" {
  name = "${var.environment}-cloudtrail-cloudwatch-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Service = "cloudtrail.amazonaws.com"
        }
        Action = "sts:AssumeRole"
      }
    ]
  })

  tags = {
    Name = "${var.environment}-cloudtrail-cloudwatch-role"
  }
}

data "aws_iam_policy_document" "cloudtrail_cloudwatch" {
  statement {
    sid    = "WriteCloudWatchLogs"
    effect = "Allow"
    actions = [
      "logs:CreateLogStream",
      "logs:PutLogEvents",
    ]
    resources = ["${aws_cloudwatch_log_group.cloudtrail.arn}:*"]
  }
}

resource "aws_iam_role_policy" "cloudtrail_cloudwatch" {
  name   = "${var.environment}-cloudtrail-cloudwatch-policy"
  role   = aws_iam_role.cloudtrail_cloudwatch.id
  policy = data.aws_iam_policy_document.cloudtrail_cloudwatch.json
}

resource "aws_cloudtrail" "this" {
  count = var.enable_cloudtrail ? 1 : 0

  name                          = local.trail_name
  s3_bucket_name                = aws_s3_bucket.cloudtrail.id
  include_global_service_events = true
  is_multi_region_trail         = true
  enable_log_file_validation    = true
  cloud_watch_logs_group_arn    = aws_cloudwatch_log_group.cloudtrail.arn
  cloud_watch_logs_role_arn     = aws_iam_role.cloudtrail_cloudwatch.arn
  kms_key_id                    = var.kms_key_arn

  tags = {
    Name = local.trail_name
  }
}

# ---------------------------------------------------------------------------
# GuardDuty
# ---------------------------------------------------------------------------
resource "aws_guardduty_detector" "this" {
  count = var.enable_guardduty ? 1 : 0

  enable = true

  tags = {
    Name = "${var.environment}-guardduty-detector"
  }
}

resource "aws_guardduty_publishing_destination" "this" {
  count = var.enable_guardduty ? 1 : 0

  detector_id     = aws_guardduty_detector.this[0].id
  destination_arn = aws_s3_bucket.guardduty[0].arn
  kms_key_arn     = var.kms_key_arn

  depends_on = [
    aws_s3_bucket_policy.guardduty[0],
    aws_kms_key_policy.guardduty[0],
  ]
}

resource "aws_s3_bucket" "guardduty" {
  count = var.enable_guardduty ? 1 : 0

  bucket_prefix = "${var.environment}-guardduty-"

  tags = {
    Name = "${var.environment}-guardduty-bucket"
  }
}

resource "aws_s3_bucket_public_access_block" "guardduty" {
  count  = var.enable_guardduty ? 1 : 0
  bucket = aws_s3_bucket.guardduty[0].id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_versioning" "guardduty" {
  count  = var.enable_guardduty ? 1 : 0
  bucket = aws_s3_bucket.guardduty[0].id
  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "guardduty" {
  count  = var.enable_guardduty ? 1 : 0
  bucket = aws_s3_bucket.guardduty[0].id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

data "aws_iam_policy_document" "guardduty_bucket_policy" {
  count = var.enable_guardduty ? 1 : 0

  statement {
    sid    = "AllowGuardDuty"
    effect = "Allow"
    principals {
      type        = "Service"
      identifiers = ["guardduty.amazonaws.com"]
    }
    actions = ["s3:PutObject"]
    resources = [
      "${aws_s3_bucket.guardduty[0].arn}/*",
    ]
  }
}

resource "aws_s3_bucket_policy" "guardduty" {
  count  = var.enable_guardduty ? 1 : 0
  bucket = aws_s3_bucket.guardduty[0].id
  policy = data.aws_iam_policy_document.guardduty_bucket_policy[0].json
}

data "aws_iam_policy_document" "guardduty_kms" {
  count = var.enable_guardduty ? 1 : 0

  statement {
    sid    = "AllowGuardDutyKMS"
    effect = "Allow"
    principals {
      type        = "Service"
      identifiers = ["guardduty.amazonaws.com"]
    }
    actions = [
      "kms:GenerateDataKey",
      "kms:Encrypt",
    ]
    resources = ["*"]
  }
}

resource "aws_kms_key_policy" "guardduty" {
  count  = var.enable_guardduty ? 1 : 0
  key_id = var.kms_key_id
  policy = data.aws_iam_policy_document.guardduty_kms[0].json
}

# ---------------------------------------------------------------------------
# CloudWatch Alarms & SNS
# ---------------------------------------------------------------------------
resource "aws_sns_topic" "alerts" {
  name = "${var.environment}-security-alerts"

  tags = {
    Name = "${var.environment}-security-alerts"
  }
}

resource "aws_sns_topic_policy" "alerts" {
  arn = aws_sns_topic.alerts.arn

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "AllowCloudWatchPublish"
        Effect = "Allow"
        Principal = {
          Service = "cloudwatch.amazonaws.com"
        }
        Action   = "sns:Publish"
        Resource = aws_sns_topic.alerts.arn
      }
    ]
  })
}

resource "aws_cloudwatch_metric_alarm" "root_account_usage" {
  alarm_name          = "${var.environment}-root-account-usage"
  comparison_operator = "GreaterThanOrEqualToThreshold"
  evaluation_periods  = 1
  metric_name         = "RootAccountUsageCount"
  namespace           = "AWS/CloudTrailMetrics"
  period              = 300
  statistic           = "Sum"
  threshold           = 1
  alarm_description   = "Critical: Root account activity detected"
  alarm_actions       = [aws_sns_topic.alerts.arn]

  tags = {
    Name = "${var.environment}-root-account-usage"
  }
}

resource "aws_cloudwatch_metric_alarm" "unauthorized_api_calls" {
  alarm_name          = "${var.environment}-unauthorized-api-calls"
  comparison_operator = "GreaterThanOrEqualToThreshold"
  evaluation_periods  = 1
  metric_name         = "UnauthorizedAPICalls"
  namespace           = "AWS/CloudTrailMetrics"
  period              = 300
  statistic           = "Sum"
  threshold           = 1
  alarm_description   = "Critical: Unauthorized API calls detected"
  alarm_actions       = [aws_sns_topic.alerts.arn]

  tags = {
    Name = "${var.environment}-unauthorized-api-calls"
  }
}

resource "aws_cloudwatch_metric_alarm" "console_signin_failures" {
  alarm_name          = "${var.environment}-console-signin-failures"
  comparison_operator = "GreaterThanOrEqualToThreshold"
  evaluation_periods  = 1
  metric_name         = "ConsoleSigninFailureCount"
  namespace           = "AWS/CloudTrailMetrics"
  period              = 300
  statistic           = "Sum"
  threshold           = 3
  alarm_description   = "Warning: Multiple console sign-in failures detected"
  alarm_actions       = [aws_sns_topic.alerts.arn]

  tags = {
    Name = "${var.environment}-console-signin-failures"
  }
}
