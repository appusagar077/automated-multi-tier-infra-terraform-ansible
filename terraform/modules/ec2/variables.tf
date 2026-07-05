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

variable "allowed_ssh_cidrs" {
  description = "List of IPs in CIDR form allowed to SSH to bastion"
  type        = list(string)
}
