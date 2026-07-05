variable "aws_region" {
  type    = string
  default = "ap-south-1"
}

variable "key_name" {
  description = "Name of an existing EC2 key pair"
  type        = string
}

variable "allowed_ssh_cidrs" {
  description = "List of IPs in CIDR form allowed to SSH to bastion"
  type        = list(string)
}

variable "db_password" {
  type      = string
  sensitive = true
}
