variable "customer_name" {
  type        = string
  description = "Name of the customer to uniquely identify the external ID and CUR resources"
}

variable "customer_account_id" {
  type        = string
  description = "AWS Account ID of the customer"
}

resource "aws_iam_role" "recost_customer_access" {
  name = "RecostCustomerAccess"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          AWS = "arn:aws:iam::163784719130:root"
        }
        Action = "sts:AssumeRole"
        Condition = {
          StringEquals = {
            "sts:ExternalId" = "recost-${var.customer_name}"
          }
        }
      }
    ]
  })
}

resource "aws_iam_role_policy" "recost_access_policy" {
  name = "RecostAccessPolicy"
  role = aws_iam_role.recost_customer_access.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "cloudwatch:GetMetricData",
          "cloudwatch:ListMetrics",
          "cur:DeleteReportDefinition",
          "cur:DescribeReportDefinitions",
          "cur:PutReportDefinition",
          "ec2:DescribeInstances",
          "ec2:DescribeSubnets",
          "s3:CreateBucket",
          "s3:DeleteBucketPolicy",
          "s3:GetBucketAcl",
          "s3:GetBucketCors",
          "s3:GetBucketLocation",
          "s3:GetBucketLogging",
          "s3:GetBucketNotification",
          "s3:GetBucketOwnershipControls",
          "s3:GetBucketPolicy",
          "s3:GetBucketRequestPayment",
          "s3:GetBucketTagging",
          "s3:GetBucketVersioning",
          "s3:GetBucketWebsite",
          "s3:GetEncryptionConfiguration",
          "s3:GetInventoryConfiguration",
          "s3:GetLifecycleConfiguration",
          "s3:GetMetricsConfiguration",
          "s3:GetPublicAccessBlock",
          "s3:GetReplicationConfiguration",
          "s3:ListAccessPoints",
          "s3:ListAllMyBuckets",
          "s3:ListBucket",
          "s3:PutBucketPolicy",
          "s3:PutInventoryConfiguration",
          "s3:PutLifecycleConfiguration",
          "s3:PutMetricsConfiguration"
        ]
        Resource = "*"
      },
      {
        Effect = "Allow"
        Action = "s3:*"
        Resource = [
          "arn:aws:s3:::recost*",
          "arn:aws:s3:::recost*/*"
        ]
      },
      {
        Effect = "Allow"
        Action = [
          "s3:PutBucketLogging",
          "s3:GetBucketLogging"
        ]
        Resource = "arn:aws:s3:::*"
      }
    ]
  })
}

output "cross_account_access_role_arn" {
  value       = aws_iam_role.recost_customer_access.arn
  description = "The ARN of the RecostCustomerAccess role"
}
