resource "aws_vpc" "medicare" {
  cidr_block           = "10.0.0.0/16"
  enable_dns_support   = true
  enable_dns_hostnames = true
  tags                 = { Name = "medicare-vpc" }
}

resource "aws_subnet" "public" {
  vpc_id                  = aws_vpc.medicare.id
  cidr_block              = "10.0.1.0/24"
  availability_zone       = "ap-south-1a"
  map_public_ip_on_launch = false
  tags                    = { Name = "medicare-public-subnet" }
}

resource "aws_subnet" "private" {
  vpc_id                  = aws_vpc.medicare.id
  cidr_block              = "10.0.2.0/24"
  availability_zone       = "ap-south-1a"
  map_public_ip_on_launch = false
  tags                    = { Name = "medicare-private-subnet" }
}

resource "aws_internet_gateway" "medicare" {
  vpc_id = aws_vpc.medicare.id
  tags   = { Name = "medicare-igw" }
}

resource "aws_route_table" "public" {
  vpc_id = aws_vpc.medicare.id
  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.medicare.id
  }
  tags = { Name = "medicare-public-route-table" }
}

resource "aws_route_table_association" "public" {
  subnet_id      = aws_subnet.public.id
  route_table_id = aws_route_table.public.id
}

resource "aws_route_table" "private" {
  vpc_id = aws_vpc.medicare.id
  tags   = { Name = "medicare-private-route-table" }
}

resource "aws_route_table_association" "private" {
  subnet_id      = aws_subnet.private.id
  route_table_id = aws_route_table.private.id
}

# FIXED: VPC default security group has no rules (deny all)
resource "aws_default_security_group" "default" {
  vpc_id = aws_vpc.medicare.id
}

# FIXED: VPC flow logs to an encrypted CloudWatch log group (kept 1 year)
resource "aws_cloudwatch_log_group" "vpc_flow_logs" {
  name              = "/medicare/vpc-flow-logs"
  retention_in_days = 365
  kms_key_id        = aws_kms_key.medicare_s3.arn
}

resource "aws_iam_role" "vpc_flow_logs" {
  name = "medicare-vpc-flow-logs-role"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Service = "vpc-flow-logs.amazonaws.com" }
      Action    = "sts:AssumeRole"
    }]
  })
}

resource "aws_iam_role_policy" "vpc_flow_logs" {
  name = "medicare-vpc-flow-logs-policy"
  role = aws_iam_role.vpc_flow_logs.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect   = "Allow"
      Action   = ["logs:CreateLogStream", "logs:PutLogEvents", "logs:DescribeLogStreams"]
      Resource = "arn:aws:logs:*:*:log-group:/medicare/vpc-flow-logs:*"
    }]
  })
}

resource "aws_flow_log" "medicare" {
  vpc_id          = aws_vpc.medicare.id
  traffic_type    = "ALL"
  log_destination = aws_cloudwatch_log_group.vpc_flow_logs.arn
  iam_role_arn    = aws_iam_role.vpc_flow_logs.arn
}
