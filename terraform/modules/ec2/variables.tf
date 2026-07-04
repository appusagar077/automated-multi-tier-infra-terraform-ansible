variable "project_name" {
  type    = string
  default = "auto-infra"
}

variable "vpc_id" {
  type = string
}

variable "public_subnet_id" {
  type = string
}

variable "private_subnet_ids" {
  type = list(string)
}

variable "key_name" {
  type = string
}

variable "instance_type" {
  type    = string
  default = "t3.micro"
}

variable "app_server_count" {
  type    = number
  default = 2
}

variable "my_ip" {
  description = "Your IP in CIDR form, for SSH to bastion. e.g. 1.2.3.4/32"
  type        = string
}
