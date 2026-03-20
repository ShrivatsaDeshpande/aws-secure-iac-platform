# AWS Secure IaC Platform

Secure AWS environment provisioned with Terraform, hardened with security best practices, and validated by automated scanning (Checkov + Trivy).

[![CI - Secure IaC](https://github.com/ShrivatsaDeshpande/aws-secure-iac-platform/actions/workflows/ci-iac.yml/badge.svg)](https://github.com/ShrivatsaDeshpande/aws-secure-iac-platform/actions/workflows/ci-iac.yml)

## What this project demonstrates

- **Infrastructure-as-Code** (Terraform) for a VPC, EC2 web server, and S3 bucket.  
- **Network security** (least-privilege security groups, restricted egress).  
- **IAM least-privilege** (scoped role for EC2 → S3 access only).  
- **Data protection** (S3 encryption, versioning, public access blocks).  
- **Platform hardening** (IMDSv2, EBS encryption).  
- **Shift-left security** (CI with Checkov/Trivy scanning).  
- **Security engineering mindset** ([Security Design Document](SECURITY_DESIGN.md)).

## Architecture

![Architecture](diagrams/architecture.png)

## Quick start

```bash
cd infrastructure
terraform init
terraform validate
