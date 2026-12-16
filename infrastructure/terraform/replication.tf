# FIXED: cross-region replication of patient documents (disaster recovery)
provider "aws" {
  alias  = "replica"
  region = "ap-southeast-1"
}

resource "aws_kms_key" "medicare_replica" {
  provider                = aws.replica
  description             = "KMS key for MediCare documents replica bucket"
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

resource "aws_s3_bucket" "medicare_replica" {
  provider = aws.replica
  bucket   = "${var.bucket_name}-replica"
  tags     = { Name = "medicare-documents-replica" }
}

resource "aws_s3_bucket_public_access_block" "medicare_replica" {
  provider                = aws.replica
  bucket                  = aws_s3_bucket.medicare_replica.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_versioning" "medicare_replica" {
  provider = aws.replica
  bucket   = aws_s3_bucket.medicare_replica.id
  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "medicare_replica" {
  provider = aws.replica
  bucket   = aws_s3_bucket.medicare_replica.id
  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm     = "aws:kms"
      kms_master_key_id = aws_kms_key.medicare_replica.arn
    }
    bucket_key_enabled = true
  }
}

resource "aws_s3_bucket_lifecycle_configuration" "medicare_replica" {
  provider = aws.replica
  bucket   = aws_s3_bucket.medicare_replica.id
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

resource "aws_s3_bucket_logging" "medicare_replica" {
  provider      = aws.replica
  bucket        = aws_s3_bucket.medicare_replica.id
  target_bucket = aws_s3_bucket.medicare_replica.id
  target_prefix = "access-logs/"
}

resource "aws_sns_topic" "medicare_replica" {
  provider          = aws.replica
  name              = "medicare-documents-replica-events"
  kms_master_key_id = aws_kms_key.medicare_replica.arn
}

resource "aws_s3_bucket_notification" "medicare_replica" {
  provider = aws.replica
  bucket   = aws_s3_bucket.medicare_replica.id
  topic {
    topic_arn = aws_sns_topic.medicare_replica.arn
    events    = ["s3:ObjectCreated:*", "s3:ObjectRemoved:*"]
  }
}

resource "aws_iam_role" "replication" {
  name = "medicare-s3-replication-role"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Service = "s3.amazonaws.com" }
      Action    = "sts:AssumeRole"
    }]
  })
}

resource "aws_iam_role_policy" "replication" {
  name = "medicare-s3-replication-policy"
  role = aws_iam_role.replication.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect   = "Allow"
        Action   = ["s3:GetReplicationConfiguration", "s3:ListBucket"]
        Resource = ["arn:aws:s3:::medicare-documents-lab"]
      },
      {
        Effect   = "Allow"
        Action   = ["s3:GetObjectVersionForReplication", "s3:GetObjectVersionAcl", "s3:GetObjectVersionTagging"]
        Resource = ["arn:aws:s3:::medicare-documents-lab/*"]
      },
      {
        Effect   = "Allow"
        Action   = ["s3:ReplicateObject", "s3:ReplicateDelete", "s3:ReplicateTags"]
        Resource = ["arn:aws:s3:::medicare-documents-lab-replica/*"]
      },
      {
        Effect   = "Allow"
        Action   = ["kms:Decrypt"]
        Resource = [aws_kms_key.medicare_s3.arn]
      },
      {
        Effect   = "Allow"
        Action   = ["kms:Encrypt"]
        Resource = [aws_kms_key.medicare_replica.arn]
      }
    ]
  })
}

resource "aws_s3_bucket_replication_configuration" "medicare" {
  depends_on = [aws_s3_bucket_versioning.medicare]
  role       = aws_iam_role.replication.arn
  bucket     = aws_s3_bucket.medicare_documents.id

  rule {
    id     = "replicate-all"
    status = "Enabled"
    filter {}
    delete_marker_replication {
      status = "Enabled"
    }
    source_selection_criteria {
      sse_kms_encrypted_objects {
        status = "Enabled"
      }
    }
    destination {
      bucket        = aws_s3_bucket.medicare_replica.arn
      storage_class = "STANDARD"
      encryption_configuration {
        replica_kms_key_id = aws_kms_key.medicare_replica.arn
      }
    }
  }
}
