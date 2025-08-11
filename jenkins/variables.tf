variable "vpc_id" {
  description = "VPC ID for Jenkins"
  type        = string
}

variable "subnet_id" {
  description = "Public subnet ID to launch Jenkins EC2"
  type        = string
}

variable "key_name" {
  description = "EC2 key pair name"
  type        = string
}
