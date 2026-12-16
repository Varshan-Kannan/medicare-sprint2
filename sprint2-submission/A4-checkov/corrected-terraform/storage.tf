variable "bucket_name" {
  description = "Name of the MediCare documents bucket"
  type        = string
  default     = "medicare-documents-lab"
}

resource "aws_s3_bucket" "medicare_documents" {
  bucket = var.bucket_name
  tags   = { Name = "medicare-documents" }
}

# FIXED: all public access blocked
resource "aws_s3_bucket_public_access_block" "medicare" {
  bucket                  = aws_s3_bucket.medicare_documents.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

data "aws_caller_identity" "current" {}

# FIXED: customer-managed KMS key with rotation and a key policy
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

# FIXED: encryption at rest with KMS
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

# FIXED: versioning
resource "aws_s3_bucket_versioning" "medicare" {
  bucket = aws_s3_bucket.medicare_documents.id
  versioning_configuration {
    status = "Enabled"
  }
}

# FIXED: lifecycle rule (old versions expire, failed uploads cleaned up)
resource "aws_s3_bucket_lifecycle_configuration" "medicare" {
  bucket = aws_s3_bucket.medicare_documents.id
  rule {
    id     = "expire-old-versions"
    status = "Enabled"
    filter {}
    noncurrent_version_expiration {
      noncurrent_days = 90
    }
    abort_incomplete_multipart_upload {
      days_after_initiation = 7
    }
  }
}

# FIXED: access logging (who read or changed which file)
resource "aws_s3_bucket_logging" "medicare" {
  bucket        = aws_s3_bucket.medicare_documents.id
  target_bucket = aws_s3_bucket.medicare_documents.id
  target_prefix = "access-logs/"
}

# FIXED: event notifications to an encrypted SNS topic
resource "aws_sns_topic" "medicare_documents" {
  name              = "medicare-documents-events"
  kms_master_key_id = aws_kms_key.medicare_s3.arn
}

resource "aws_s3_bucket_notification" "medicare" {
  bucket = aws_s3_bucket.medicare_documents.id
  topic {
    topic_arn = aws_sns_topic.medicare_documents.arn
    events    = ["s3:ObjectCreated:*", "s3:ObjectRemoved:*"]
  }
}
