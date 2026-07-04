variable "aws_region" {
  type    = string
  default = "ap-south-1"
}

variable "key_name" {
  description = "Name of an existing EC2 key pair"
  type        = string
}

variable "my_ip" {
  description = "Your IP in CIDR form for bastion SSH, e.g. 49.207.10.5/32"
  type        = string
}

variable "db_password" {
  type      = string
  sensitive = true
}
