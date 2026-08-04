# AWS CI/CD Deployment Pipeline Lab

This repository contains a complete Infrastructure as Code (IaC) and CI/CD setup to provision AWS infrastructure and deploy a containerized application automatically.

## Architecture & Tools
* **Infrastructure Provisioning:** Terraform (EC2, ECR, IAM, Security Groups)
* **Configuration Management:** Ansible
* **CI/CD Pipeline:** GitHub Actions
* **Containerization:** Docker & Amazon ECR

## Repository Structure
* `main.tf` - Terraform configuration for AWS infrastructure
* `playbook.yml` - Ansible playbook for host setup and container deployment
* `inventory.ini` - Ansible target host inventory
* `.github/workflows/deploy.yml` - GitHub Actions pipeline definition

## How to Run
1. Provision infrastructure locally: `terraform apply`
2. Update `inventory.ini` with your instance public IP.
3. Push to `main` branch to trigger the automated build and deployment pipeline.
