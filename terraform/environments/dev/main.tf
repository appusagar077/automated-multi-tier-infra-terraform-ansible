module "vpc" {
  source = "../../modules/vpc"
}

module "ec2" {
  source             = "../../modules/ec2"
  vpc_id             = module.vpc.vpc_id
  public_subnet_id   = module.vpc.public_subnet_ids[0]
  private_subnet_ids = module.vpc.private_subnet_ids
  key_name           = var.key_name
  allowed_ssh_cidrs  = var.allowed_ssh_cidrs
}

module "alb" {
  source            = "../../modules/alb"
  vpc_id            = module.vpc.vpc_id
  public_subnet_ids = module.vpc.public_subnet_ids
  app_instance_ids  = module.ec2.app_instance_ids
}

module "rds" {
  source             = "../../modules/rds"
  vpc_id             = module.vpc.vpc_id
  private_subnet_ids = module.vpc.private_subnet_ids
  app_sg_id          = module.ec2.app_sg_id
  db_password        = var.db_password
}

# Generates a ready-to-use Ansible inventory as soon as infra is up.
# This is just a file write (no remote exec) so it stays idempotent
# and doesn't fight Terraform's model like a provisioner would.
resource "local_file" "ansible_inventory" {
  filename = "${path.module}/../../../ansible/inventory/hosts.ini"
  content = templatefile("${path.module}/templates/inventory.tpl", {
    bastion_ip    = module.ec2.bastion_public_ip
    app_ips       = module.ec2.app_private_ips
    monitoring_ip = module.ec2.monitoring_private_ip
  })
}
