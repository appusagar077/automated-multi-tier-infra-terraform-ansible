# Automated Multi-Tier Infrastructure with Terraform + Ansible

Provisions a multi-tier AWS environment with Terraform, then configures and
deploys onto it with Ansible — hardening, app deployment, and a
Prometheus + Grafana monitoring stack.

## Architecture

- **VPC** with 2 public + 2 private subnets across 2 AZs, single NAT gateway
- **Bastion host** (public subnet) — only entry point via SSH
- **App servers** (private subnet, x2) — run the app behind Nginx
- **Monitoring server** (private subnet) — Prometheus + Grafana
- **RDS Postgres** (private subnet) — app database
- **ALB** (public) — routes internet traffic to app servers

```
Internet -> ALB -> App servers (private) -> RDS (private)
Internet -> Bastion (public) -> SSH -> App/Monitoring servers (private)
```

## Why Terraform + Ansible together

Terraform provisions *desired-state* infrastructure (what exists).
Ansible handles *procedural configuration* (what's installed/running on it).
Keeping them separate — rather than calling Ansible from a Terraform
provisioner — keeps `terraform apply` idempotent and debuggable, and
lets each tool do the job it's actually good at.

## Workflow

1. **Provision infra:**
   ```
   cd terraform/environments/dev
   terraform init
   terraform apply -var="key_name=my-keypair" -var='allowed_ssh_cidrs=["YOUR_IP/32"]' -var="db_password=..."
   ```
   This also auto-generates `ansible/inventory/hosts.ini` from the
   real IPs via a `local_file` resource — no manual copy-pasting.

2. **Configure + deploy:**
   ```
   cd ../../../ansible
   ansible-playbook playbook.yml
   ```
   This hardens every server, installs `node_exporter` everywhere,
   deploys the app + Nginx on app servers, and sets up
   Prometheus/Grafana on the monitoring server.

3. ## Access

- App: `http://auto-infra-alb-1580072983.ap-south-1.elb.amazonaws.com`
- Bastion: `52.66.107.60`
- App servers (private): `10.0.11.92`, `10.0.12.25`
- Monitoring server (private): `10.0.11.141`
- RDS endpoint: `auto-infra-db.ct8a4k4cqyir.ap-south-1.rds.amazonaws.com:5432`

## Repo structure

```
terraform/
  modules/{vpc,ec2,alb,rds}
  environments/dev
ansible/
  roles/{hardening,nginx_app,node_exporter,monitoring_stack}
  inventory/     <- auto-generated
  playbook.yml
```

## Notes / things to still fill in per-user

- Replace the S3 backend bucket name and DynamoDB lock table in `providers.tf`
- Set `app_repo_url` in `ansible/roles/nginx_app/defaults/main.yml`
- Set `deploy_public_key_path` in `ansible/roles/hardening/defaults/main.yml`
