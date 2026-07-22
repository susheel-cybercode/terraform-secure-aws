# terraform-secure-aws

A **secure-by-default** Terraform baseline for AWS infrastructure, implementing CIS AWS Foundations Benchmark and NIST 800-53 controls.

## What This Provides

- **VPC** with flow logs, public/private subnets across 2 AZs, NAT Gateway, least-privilege routing
- **IAM** password policy, least-privilege roles (EC2 SSM-only), no full-admin roles
- **S3 buckets** with public access blocked, versioning, AES-256 encryption, lifecycle policies
- **KMS keys** with automatic rotation for S3/CloudTrail
- **CloudTrail** multi-region trail with log validation and CloudWatch integration
- **GuardDuty** enabled with S3/CloudWatch publishing
- **CloudWatch** alarms for root activity, unauthorized API calls, console sign-in failures
- **SNS** topic for security alerting

## Prerequisites

- Terraform 1.5+
- AWS CLI configured with appropriate credentials
- An existing S3 bucket for remote state (see `examples/complete/backend.tf`)

## Quick Start

```bash
git clone <repo-url>
cd terraform-secure-aws/examples/complete
cp terraform.tfvars.example terraform.tfvars
# edit terraform.tfvars with your values
terraform init
terraform plan
terraform apply
```

## Module Documentation

| Module       | Description                                      |
|-------------|--------------------------------------------------|
| networking  | VPC, subnets, route tables, NAT, flow logs, SGs  |
| security    | IAM policies/roles, S3 buckets, KMS keys         |
| monitoring  | CloudTrail, GuardDuty, CloudWatch alarms, SNS    |

## Security Benchmarks Applied

- **CIS AWS Foundations Benchmark v1.4**
  - 1.1 – IAM password policy
  - 1.3 – No root access keys
  - 2.1 – CloudTrail enabled
  - 2.7 – CloudTrail log validation
  - 3.1 – GuardDuty enabled
  - 3.2 – VPC flow logs enabled
  - 3.3 – S3 public access blocked
- **NIST SP 800-53**
  - AC-2 – Account management
  - AU-2 – Audit events
  - SC-8 – Transmission confidentiality
  - SC-28 – Data-at-rest protection
  - SI-4 – System monitoring

## Cost Considerations

- NAT Gateway (~$32/month per AZ)
- GuardDuty (~$1.25/month per million events)
- CloudTrail (first trail free, management events free)
- VPC Flow Logs (CloudWatch Logs costs apply)
- KMS keys ($1/month per key)
- S3 (standard rates apply)
