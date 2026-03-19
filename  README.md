# Secure IaC Platform – AWS Dev Environment

This project provisions a **secure-by-default AWS environment** using Terraform, with CI-enforced security scanning (Checkov and tfsec) to block insecure changes before deployment.[web:18][web:21][web:24][web:26][web:32]

## Goals

- Model a realistic “small app + data store” deployment on AWS, fully managed as Infrastructure-as-Code.
- Apply least-privilege network and IAM design for a single app server and S3 bucket.
- Integrate policy-as-code style security checks into CI so misconfigurations fail the pipeline.[web:18][web:24][web:30][web:32]

## Architecture

- One dedicated VPC (`10.0.0.0/16`) with a single public subnet (`10.0.1.0/24`).
- Internet-facing EC2 instance running Nginx (demo app).
- Security Group:
  - HTTP (80/tcp) from anywhere.
  - SSH (22/tcp) restricted to a configurable admin CIDR.
- Private S3 bucket for application data:
  - Public access blocked at the account level.
  - Server-side encryption enabled with AES-256.
- EC2 IAM role limited to the S3 bucket (list/get/put only).[web:31][web:32][web:34]

The high-level architecture looks like this (see `diagrams/architecture.drawio`):

- Client → Internet → IGW → Public Subnet → App EC2 instance → S3 bucket.

## Technologies

- Terraform 1.6 (AWS provider 5.x).
- AWS: VPC, Subnet, Internet Gateway, Route Table, EC2, Security Group, S3, IAM Role/Policy/Instance Profile.
- GitHub Actions CI:
  - `terraform fmt`, `terraform validate`.
  - Checkov for Terraform security scanning.
  - tfsec for additional Terraform static analysis.[web:26][web:27][web:29][web:32]

## Getting started

### Prerequisites

- AWS account and IAM user/role with permissions to manage:
  - VPC, Subnets, IGW, EC2, S3, IAM.
- AWS credentials configured locally (`AWS_ACCESS_KEY_ID`, `AWS_SECRET_ACCESS_KEY`, `AWS_REGION` or profile).
- Terraform >= 1.6.0 installed.

### Clone and initialise

```bash
git clone https://github.com/<your-username>/secure-iac-platform.git
cd secure-iac-platform/infrastructure

terraform init
