variable "ami_id" {
  description = "Valid Linux AMI ID in the selected AWS region"
  type        = string
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t3.micro"
}
