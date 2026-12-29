# AWS Secure IaC Platform

[![CI - Secure IaC](https://github.com/ShrivatsaDeshpande/aws-secure-iac-platform/actions/workflows/ci-iac.yml/badge.svg)](https://github.com/ShrivatsaDeshpande/aws-secure-iac-platform/actions/workflows/ci-iac.yml)

A small AWS environment built with Terraform, hardened, and scanned in CI with Checkov and Trivy.

## Architecture

![Architecture](diagrams/architecture.png)

| Area | What is in place |
| --- | --- |
| Network | Dedicated VPC, SSH limited to an admin CIDR, outbound traffic limited to ports 80 and 443 |
| Compute | Ubuntu 22.04 with Nginx, IMDSv2 enforced, encrypted root volume, detailed monitoring |
| Storage | S3 with SSE-S3 encryption, versioning and all public access blocked |
| Identity | EC2 role limited to get, put and list on one bucket |

## Security scan results

Checkov passes **54 of 65** checks. The other 11 are deliberate trade-offs for a demo, such as public HTTP. They are listed in [`.checkov.yaml`](.checkov.yaml) and explained in the [security design document](SECURITY_DESIGN.md), which also covers the threat model. Any new finding fails the Checkov step.

## Quick start

You need Terraform 1.5 or later. To deploy, you also need AWS credentials and an SSH public key.

```bash
cd infrastructure
terraform init
terraform validate
terraform plan -var="allowed_ssh_cidr=<your-ip>/32" -var="public_key_path=~/.ssh/id_ed25519.pub"
```

`terraform apply` creates billable AWS resources. Run `terraform destroy` when you finish.

## Repository layout

```text
infrastructure/       Terraform code
diagrams/             Architecture diagram
SECURITY_DESIGN.md    Threat model, controls and accepted risks
.checkov.yaml         Accepted scan findings
.github/workflows/    CI: format, validate, Checkov, Trivy
```
