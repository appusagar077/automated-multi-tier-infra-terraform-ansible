output "bastion_public_ip" {
  value = module.ec2.bastion_public_ip
}

output "app_private_ips" {
  value = module.ec2.app_private_ips
}

output "monitoring_private_ip" {
  value = module.ec2.monitoring_private_ip
}

output "alb_dns_name" {
  value = module.alb.alb_dns_name
}

output "db_endpoint" {
  value = module.rds.db_endpoint
}
