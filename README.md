# 🚀 Automated Multi-Tier Infrastructure with Terraform & Ansible

![Terraform](https://img.shields.io/badge/Terraform-844FBA?style=for-the-badge&logo=terraform&logoColor=white)
![Ansible](https://img.shields.io/badge/Ansible-EE0000?style=for-the-badge&logo=ansible&logoColor=white)
![AWS](https://img.shields.io/badge/AWS-232F3E?style=for-the-badge&logo=amazonaws&logoColor=white)
![Nginx](https://img.shields.io/badge/Nginx-009639?style=for-the-badge&logo=nginx&logoColor=white)

Provisions a multi-tier AWS environment from scratch with **Terraform**, then hardens, configures, and deploys onto it with **Ansible** — zero manual clicks in the AWS console.

---

## 📋 Table of contents

- [Overview](#-overview)
- [Architecture](#-architecture)
- [Tech stack](#-tech-stack)
- [Screenshots](#-screenshots)
- [Getting started](#-getting-started)
- [Debugging notes](#-debugging-notes--lessons-learned)
- [Repo structure](#-repo-structure)
- [Future improvements](#-future-improvements)

---

## 🧭 Overview

This project provisions a real, working multi-tier AWS environment — network, compute, load balancing, and database — entirely through code. It's the infrastructure-automation counterpart to my container/serverless projects (EKS, ECS Fargate), covering the other core DevOps skill: provisioning and configuring raw servers.

**What it builds:**
- A VPC with public + private subnets across 2 AZs
- A bastion host as the only SSH entry point
- 2 app servers running a Node.js Todo app behind Nginx
- An Application Load Balancer distributing traffic
- An RDS Postgres database
- A monitoring server (Prometheus + Grafana roles included, in progress)

---

## 🏗️ Architecture

![VPC Resource Map](screenshots/vpc-resource-map.png)

```
Internet ──► ALB ──► App servers (private) ──► RDS (private)
Admin ──► Bastion (public) ──SSH──► App / Monitoring servers (private)
```

- **Public subnet:** ALB, Bastion, NAT Gateway
- **Private subnet:** App servers ×2, Monitoring server, RDS

### Terraform + Ansible workflow

```
┌─────────────┐        ┌──────────────────┐        ┌─────────────┐
│  Terraform  │───────►│  Inventory file  │───────►│   Ansible   │
│ Provisions  │        │  Auto-generated  │        │  Configures │
│  AWS infra  │        │       IPs        │        │   servers   │
└─────────────┘        └──────────────────┘        └─────────────┘
      │                                                    │
      ▼                                                    ▼
 VPC, subnets, NAT                                Harden, install Nginx
   EC2, ALB, RDS                                       Deploy app
```

Terraform handles **desired-state infrastructure** — Ansible handles **procedural configuration**. Kept as two separate steps (no `remote-exec` provisioners) so `terraform apply` stays idempotent and debuggable.

---

## 🛠️ Tech stack

| Layer | Tool |
|---|---|
| Infrastructure provisioning | Terraform (modular: vpc, ec2, alb, rds) |
| Configuration management | Ansible (roles: hardening, nginx_app, node_exporter, monitoring_stack) |
| Compute | AWS EC2 (Ubuntu 22.04) |
| Load balancing | AWS Application Load Balancer |
| Database | AWS RDS (Postgres) |
| Web server | Nginx (reverse proxy) |
| App | Node.js / Express |

---

## 📸 Screenshots

**App live, served through the ALB:**
![App live](screenshots/app-live.png) <img width="1920" height="1080" alt="app-live" src="https://github.com/user-attachments/assets/0a9c1889-8fcf-425b-9d72-164605e2041e" />


**Terraform provisioning output:**
![Terraform output](screenshots/terraform-output.png) <img width="1210" height="301" alt="terra-output" src="https://github.com/user-attachments/assets/81878d37-7c10-4948-ac6d-3c9c86ed14b6" />


**Ansible configuration run — all hosts green:**
![Ansible recap](screenshots/ansible-recap.png) <img width="1920" height="341" alt="ansible-conf" src="https://github.com/user-attachments/assets/cc18143c-03e1-46f4-94e4-6e7584cac644" />


**EC2 instances — bastion, app servers, monitoring:**
![EC2 instances](screenshots/ec2-instances.png) <img width="1920" height="1080" alt="terra-infra-pro" src="https://github.com/user-attachments/assets/ee1a177a-4a7e-4e77-9b3a-556def8281c7" />


**ALB target group — healthy targets:**
![Target group healthy](screenshots/alb-target-healthy.png) <img width="1920" height="1080" alt="tgs" src="https://github.com/user-attachments/assets/474312d5-356a-4021-888a-dd0796eed084" />


**RDS database — available:**
![RDS available](screenshots/rds-available.png) <img width="1920" height="1080" alt="rds" src="https://github.com/user-attachments/assets/2df5cc8c-2ece-4dfc-8795-0021430906bf" />


---

## 🚀 Getting started

### Prerequisites
- AWS account + CLI configured (`aws configure` or an IAM role)
- Terraform >= 1.6, Ansible installed
- An EC2 key pair created in your target region

### 1. Provision infrastructure

Navigate to the dev environment folder, initialize Terraform, then apply with your key pair name, your IP (in CIDR form), and a database password:

```
cd terraform/environments/dev
terraform init
terraform apply -var="key_name=<your-keypair>" -var='allowed_ssh_cidrs=["<your-ip>/32"]' -var="db_password=<your-db-password>"
```

This also auto-generates `ansible/inventory/hosts.ini` with the real server IPs.

### 2. Configure + deploy

From the ansible folder, run the playbook with your private key:

```
cd ../../../ansible
ansible-playbook playbook.yml --private-key ~/.ssh/<your-keypair>.pem
```

### 3. Access
- **App:** the `alb_dns_name` from `terraform output`
- **Bastion:** `ssh -i <your-key>.pem ubuntu@<bastion_public_ip>`

---

## 🐛 Debugging notes & lessons learned

Real issues hit and fixed while building this — kept here because the debugging was as valuable as the build itself:

- **ALB health checks failing on a healthy app** — the app returns a `302` redirect on `/`, but the default health check matcher only accepts `200`. Fixed by setting `matcher = "200-399"` on the target group.
- **Security group gaps** — ports for the monitoring stack (3000, 9090) were never opened between servers, a reminder that "installed" ≠ "reachable."
- **Bastion access breaking on IP change** — refactored from a single `my_ip` variable to a `list(string)` of `allowed_ssh_cidrs`, since manually patching security groups via CLI gets silently wiped by the next `terraform apply`.
- **SSH ProxyCommand needs an explicit key** — relying on `ssh-agent` alone for the bastion hop is fragile across sessions; the inventory template now passes `-i <key>` explicitly in the `ProxyCommand`.

---

## 📁 Repo structure

```
terraform/
  modules/{vpc,ec2,alb,rds}
  environments/dev
ansible/
  roles/{hardening,nginx_app,node_exporter,monitoring_stack}
  inventory/     ← auto-generated by terraform
  playbook.yml
screenshots/
```

---

## 🔮 Future improvements

- Full Prometheus + Grafana dashboards with verified live metrics
- CI/CD pipeline (GitHub Actions) running `terraform plan` on PRs
- Auto-scaling group instead of fixed app server count
- HTTPS via ACM + Route 53

---

## 👤 Author

**Sagar S M** — Cloud & DevOps Engineer
[LinkedIn](https://linkedin.com/in/sagar-sm) · [GitHub](https://github.com/appusagar077)
