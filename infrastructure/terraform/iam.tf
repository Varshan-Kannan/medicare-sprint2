resource "aws_iam_role" "medicare" {
  name = "medicare-ec2-role"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Service = "ec2.amazonaws.com" }
      Action    = "sts:AssumeRole"
    }]
  })
}

resource "aws_iam_instance_profile" "medicare" {
  name = "medicare-ec2-profile"
  role = aws_iam_role.medicare.name
}

# Remediated: least-privilege policy (secure-v2)
resource "aws_iam_role_policy" "medicare" {
  name = "medicare-least-privilege-policy"
  role = aws_iam_role.medicare.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid      = "MedicareDocumentsBucketAccess"
        Effect   = "Allow"
        Action   = ["s3:GetObject", "s3:PutObject", "s3:ListBucket"]
        Resource = ["arn:aws:s3:::medicare-documents", "arn:aws:s3:::medicare-documents/*"]
      },
      {
        Sid      = "ApplicationLogging"
        Effect   = "Allow"
        Action   = ["logs:CreateLogStream", "logs:PutLogEvents"]
        Resource = "arn:aws:logs:*:*:log-group:/medicare/*"
      }
    ]
  })
}
