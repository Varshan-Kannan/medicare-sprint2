# BEFORE version of storage.tf (MediCare documents bucket)

# Scanned with Checkov: 4 storage checks FAIL
#   CKV_AWS_18   - no S3 access logging
#   CKV2_AWS_61  - no lifecycle configuration
#   CKV2_AWS_62  - no event notifications
#   CKV_AWS_144  - no cross-region replication
# Already secure here: public access block, KMS encryption with rotation, versioning.

variable "bucket_name" {
  description = "Name of the MediCare documents bucket"
  type        = string
  default     = "medicare-documents-lab"
}

resource "aws_s3_bucket" "medicare_documents" {
  bucket = var.bucket_name
  tags   = { Name = "medicare-documents" }
}

# Public access blocked
resource "aws_s3_bucket_public_access_block" "medicare" {
  bucket                  = aws_s3_bucket.medicare_documents.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

data "aws_caller_identity" "current" {}

# Customer-managed KMS key with rotation and a key policy
resource "aws_kms_key" "medicare_s3" {
  description             = "KMS key for MediCare documents bucket"
  deletion_window_in_days = 30
  enable_key_rotation     = true

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Sid       = "AllowAccountAdmin"
      Effect    = "Allow"
      Principal = { AWS = "arn:aws:iam::${data.aws_caller_identity.current.account_id}:root" }
      Action    = "kms:*"
      Resource  = "*"
    }]
  })
}

# Encryption at rest with KMS
resource "aws_s3_bucket_server_side_encryption_configuration" "medicare" {
  bucket = aws_s3_bucket.medicare_documents.id
  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm     = "aws:kms"
      kms_master_key_id = aws_kms_key.medicare_s3.arn
    }
    bucket_key_enabled = true
  }
}

# Versioning
resource "aws_s3_bucket_versioning" "medicare" {
  bucket = aws_s3_bucket.medicare_documents.id
  versioning_configuration {
    status = "Enabled"
  }
}

# MISSING (Checkov failures):
#   - no aws_s3_bucket_logging                 -> CKV_AWS_18
#   - no aws_s3_bucket_lifecycle_configuration -> CKV2_AWS_61
#   - no aws_s3_bucket_notification            -> CKV2_AWS_62
#   - no replication configuration             -> CKV_AWS_144
