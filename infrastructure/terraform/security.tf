# Remediated for the A4 Checkov assessment (secure-v2).
resource "aws_security_group" "medicare_web" {
  name        = "medicare-web-security-group"
  description = "MediCare web server security group"
  vpc_id      = aws_vpc.medicare.id

  # KEPT OPEN (accepted risk): public web traffic must reach the site
  ingress {
    description = "HTTPS access for public website"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # FIXED: SSH only from inside the VPC (admins come in via bastion / SSM)
  ingress {
    description = "SSH from inside the VPC only"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [aws_vpc.medicare.cidr_block]
  }

  # FIXED: backend API only reachable inside the VPC
  ingress {
    description = "Backend API from inside the VPC only"
    from_port   = 5001
    to_port     = 5001
    protocol    = "tcp"
    cidr_blocks = [aws_vpc.medicare.cidr_block]
  }

  # FIXED: MongoDB never exposed to the internet
  ingress {
    description = "MongoDB from inside the VPC only"
    from_port   = 27017
    to_port     = 27017
    protocol    = "tcp"
    cidr_blocks = [aws_vpc.medicare.cidr_block]
  }

  # FIXED: outbound limited to HTTPS (updates, APIs) instead of everything
  egress {
    description = "Outbound HTTPS only"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
}