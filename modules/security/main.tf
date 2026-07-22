# ---------------------------------------------------------------------------
# IAM Password Policy
# ---------------------------------------------------------------------------
resource "aws_iam_account_password_policy" "strict" {
  minimum_password_length      = 14
  require_lowercase_characters = true
  require_uppercase_characters = true
  require_numbers              = true
  require_symbols              = true
  allow_users_to_change_password = true
  max_password_age             = 90
  password_reuse_prevention    = 24
  hard_expiry                  = false
}

# ---------------------------------------------------------------------------
# EC2 Role – SSM only (no full admin)
# ---------------------------------------------------------------------------
resource "aws_iam_role" "ec2_ssm" {
  name = "${var.environment}-ec2-ssm-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Service = "ec2.amazonaws.com"
        }
        Action = "sts:AssumeRole"
      }
    ]
  })

  tags = {
    Name = "${var.environment}-ec2-ssm-role"
  }
}

resource "aws_iam_role_policy_attachment" "ec2_ssm" {
  role       = aws_iam_role.ec2_ssm.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

resource "aws_iam_instance_profile" "ec2_ssm" {
  name = "${var.environment}-ec2-ssm-profile"
  role = aws_iam_role.ec2_ssm.name

  tags = {
    Name = "${var.environment}-ec2-ssm-profile"
  }
}

# ---------------------------------------------------------------------------
# Least-Privilege Policy Example
# ---------------------------------------------------------------------------
data "aws_iam_policy_document" "least_privilege_example" {
  statement {
    sid    = "ReadOnlyAccess"
    effect = "Allow"
    actions = [
      "ec2:Describe*",
      "s3:Get*",
      "s3:List*",
      "cloudwatch:Describe*",
      "cloudwatch:Get*",
      "cloudwatch:List*",
    ]
    resources = ["*"]
  }

  statement {
    sid    = "DenySecurityModifications"
    effect = "Deny"
    actions = [
      "iam:Attach*",
      "iam:Create*",
      "iam:Delete*",
      "iam:Put*",
      "iam:Update*",
    ]
    resources = ["*"]
  }
}

resource "aws_iam_policy" "least_privilege_example" {
  name        = "${var.environment}-least-privilege-policy"
  description = "Example least-privilege IAM policy"
  policy      = data.aws_iam_policy_document.least_privilege_example.json

  tags = {
    Name = "${var.environment}-least-privilege-policy"
  }
}

# ---------------------------------------------------------------------------
# S3 – Private Bucket
# ---------------------------------------------------------------------------
resource "aws_s3_bucket" "private" {
  bucket_prefix = "${var.environment}-secure-bucket-"

  tags = {
    Name = "${var.environment}-secure-bucket"
  }
}

resource "aws_s3_bucket_public_access_block" "private" {
  bucket = aws_s3_bucket.private.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_versioning" "private" {
  bucket = aws_s3_bucket.private.id
  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "private" {
  bucket = aws_s3_bucket.private.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

resource "aws_s3_bucket_policy" "enforce_tls" {
  bucket = aws_s3_bucket.private.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid       = "EnforceTLS"
        Effect    = "Deny"
        Principal = "*"
        Action    = "s3:*"
        Resource = [
          aws_s3_bucket.private.arn,
          "${aws_s3_bucket.private.arn}/*",
        ]
        Condition = {
          Bool = {
            "aws:SecureTransport" = "false"
          }
        }
      },
    ]
  })
}

resource "aws_s3_bucket_lifecycle_configuration" "private" {
  bucket = aws_s3_bucket.private.id

  rule {
    id     = "transition-to-infrequent-access"
    status = "Enabled"

    transition {
      days          = 30
      storage_class = "STANDARD_IA"
    }

    transition {
      days          = 90
      storage_class = "GLACIER"
    }
  }

  rule {
    id     = "expire-old-versions"
    status = "Enabled"

    noncurrent_version_expiration {
      noncurrent_days = 365
    }
  }
}

# ---------------------------------------------------------------------------
# KMS – Key for S3 / CloudTrail
# ---------------------------------------------------------------------------
resource "aws_kms_key" "s3_cloudtrail" {
  description             = "KMS key for S3 and CloudTrail encryption"
  deletion_window_in_days = 30
  enable_key_rotation     = true

  tags = {
    Name = "${var.environment}-s3-cloudtrail-key"
  }
}

resource "aws_kms_alias" "s3_cloudtrail" {
  name          = "alias/${var.environment}-s3-cloudtrail-key"
  target_key_id = aws_kms_key.s3_cloudtrail.key_id
}
