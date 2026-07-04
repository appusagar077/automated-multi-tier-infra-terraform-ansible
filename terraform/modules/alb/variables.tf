variable "project_name" {
  type    = string
  default = "auto-infra"
}

variable "vpc_id" {
  type = string
}

variable "public_subnet_ids" {
  type = list(string)
}

variable "app_instance_ids" {
  type = list(string)
}
