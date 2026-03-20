# Secure IaC Platform – AWS Dev Environment

[![CI - Secure IaC](https://github.com/ShrivatsaDeshpande/aws-secure-iac-platform/actions/workflows/ci-iac.yml/badge.svg)](https://github.com/ShrivatsaDeshpande/aws-secure-iac-platform/actions/workflows/ci-iac.yml)

This project provisions a **secure-by-default AWS environment** using Terraform, with CI-enforced security scanning (Checkov + Trivy) to block insecure changes before deployment.

## Architecture

```mermaid
graph TB
    Client[Client / Browser] -->|HTTP 80| IGW["Internet Gateway"]
    Client -->|SSH 22<br/>Admin CIDR| IGW
    IGW --> RT["Public Route Table<br/>0.0.0.0/0 → IGW"]
    RT --> PS["Public Subnet<br/>10.0.1.0/24"]
    PS --> EC2["EC2 App Server<br/>Ubuntu 22.04<br/>Nginx<br/>IMDSv2<br/>Encrypted EBS"]
    EC2 --> S3["S3 app-data<br/>SSE-S3 AES256<br/>Versioning<br/>Public access blocked"]
    EC2 -.->|IAM Role| IAM["Scoped S3 Access<br/>Get/Put/List"]
    EC2 -.-> SG["Security Group<br/>HTTP 80: 0.0.0.0/0<br/>SSH 22: Admin CIDR<br/>Egress: 80/443"]
    
    classDef aws fill:#FF9900,stroke:#333,stroke-width:3px
    classDef s3 fill:#FFBBCC,stroke:#333,stroke-width:3px
    classDef internet fill:#E1F5FE,stroke:#333,stroke-width:3px
    
    class IGW,RT,PS,EC2,IAM,SG aws
    class S3 s3
    class Client internet



Goals
Model a realistic "small app + data store" deployment on AWS, fully managed as Infrastructure-as-Code

Apply least-privilege network and IAM design for single app server + S3 bucket

Integrate policy-as-code security checks into CI so misconfigurations fail the pipeline

Demonstrate security engineering thought process: SECURITY_DESIGN.md

Key Security Features Implemented
Network: Dedicated VPC, restricted SSH (admin CIDR only), HTTP egress limited to 80/443

Platform: IMDSv2 enforced, root EBS encrypted, detailed CloudWatch monitoring

Data: S3 SSE-S3 encryption, versioning enabled, public access fully blocked

IAM: EC2 instance role scoped to app S3 bucket only (GetObject/PutObject/ListBucket)

Technologies
Terraform 1.6 (AWS provider 5.x)

AWS: VPC, EC2 (Ubuntu 22.04 + Nginx), S3, IAM Role/Policy, Security Groups

CI/CD: GitHub Actions with terraform validate + Checkov + Trivy IaC scanning

Getting Started
Prerequisites
AWS account with VPC/EC2/S3/IAM permissions

Terraform >= 1.6.0

AWS credentials configured locally

Local Setup
bash
cd infrastructure
terraform init
terraform fmt -check    # Enforced by CI
terraform validate      # Enforced by CI
terraform plan
CI Pipeline
All changes trigger automated security scanning: Actions

Security Validation Results
54/65 Checkov checks passed
24/34 tfsec checks passed
Remaining findings documented as intentional demo trade-offs in SECURITY_DESIGN.md

