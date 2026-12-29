# Security Design Document – Secure IaC Platform

## 1. Overview

This document describes the security design of the **Secure IaC Platform** project.  
The goal of the project is to model a small but realistic AWS deployment using Infrastructure-as-Code (Terraform), and to enforce security best practices using automated static analysis (tfsec and Checkov) and CI.

The environment is intentionally simple: a single web server in a dedicated VPC, a private S3 bucket for application data, and a Git-based workflow where all changes are gated by automated checks before deployment.

---

## 2. Scope and assumptions

**In scope:**

- Terraform code under `infrastructure/` (VPC, subnet, IGW, route table, security group, EC2 instance, S3 bucket, IAM role/policy/instance profile).
- CI workflow under `.github/workflows/ci-iac.yml` (formatting, validation, security scanning).
- Static analysis findings from tfsec and Checkov and the corresponding mitigations documented here.

**Out of scope (for this demo):**

- Production-grade multi-account setup or complex networking (Transit Gateway, Control Tower, etc.).
- Centralised logging/monitoring stacks (e.g. full SIEM).
- Secrets management (no hard-coded secrets are used in this project; secrets would be handled by a dedicated system in a real environment).

**Assumptions:**

- The infrastructure is deployed into a non-production AWS account (lab / dev).
- State is stored locally for the demo; a remote, encrypted backend (e.g. S3 + DynamoDB) would be added for a real deployment.

---

## 3. Threat model

### 3.1 Assets

- Application EC2 instance and its configuration.
- Application data stored in an S3 bucket.
- IAM role and policies attached to the instance.
- Terraform code and pipeline definitions in the Git repository.

### 3.2 Adversaries

- **External attackers** on the internet:
  - Attempting to reach exposed services, exploit misconfigurations, or move laterally.
- **Malicious or careless insiders**:
  - Trying to introduce insecure Terraform changes.
- **Opportunistic attackers**:
  - Scanning for misconfigured S3 buckets or overly permissive security groups.

### 3.3 High-level risks

- Publicly exposed services or instances with insecure configurations.
- Overly permissive security groups (wide ingress/egress).
- Overly permissive IAM policies allowing data exfiltration or privilege escalation.
- Unencrypted or publicly accessible S3 data.
- Lack of visibility into network traffic and bucket access.
- Insecure infrastructure changes merged to main without review or automated checks.

---

## 4. Security controls

### 4.1 Network-level controls

- Dedicated VPC (`10.0.0.0/16`) with a single public subnet (`10.0.1.0/24`).
- Internet access via an Internet Gateway and explicit route table.
- Security Group for the app instance:
  - HTTP (port 80) ingress from `0.0.0.0/0` to expose the demo web server.
  - SSH (port 22) ingress restricted to a configurable admin CIDR (`allowed_ssh_cidr`), with a safe, non-public default.
  - Egress restricted to HTTP (80) and HTTPS (443) only, modelling least-privilege outbound access.

**Rationale:**  
The HTTP rule is intentionally open to simulate a public web application, while SSH is restricted and outbound traffic is tightly scoped, demonstrating control over both ingress and egress.

---

### 4.2 Identity and access management (IAM)

- EC2 instance uses an IAM **role** via an instance profile; no long-lived access keys are stored on the instance.
- IAM policy for the app instance:
  - Grants only `s3:GetObject`, `s3:PutObject`, and `s3:ListBucket` on the specific application S3 bucket and its objects.
  - No wildcard principals, no full administrative policies, and no `*` actions.

**Rationale:**  
This aligns with least-privilege principles: the instance can only interact with its own bucket and only with the actions it needs.

---

### 4.3 Data protection

- S3 bucket is configured with:
  - Server-side encryption using SSE-S3 (`AES256`).
  - Block public access at the bucket level (all four public access block flags set to `true`).
  - Versioning enabled to protect against accidental or malicious deletion/modification.

- EC2 instance:
  - Root EBS volume encryption enabled.
  - No secrets or credentials stored in user data.

**Rationale:**  
Data at rest is encrypted by default and cannot be made public accidentally. Bucket versioning adds resilience, and EBS encryption protects disk contents.

---

### 4.4 Platform hardening

- EC2 instance:
  - Uses the latest available Ubuntu 22.04 LTS AMI from Canonical.
  - Enforces **IMDSv2** (Instance Metadata Service v2) by requiring tokens.
  - Enables detailed monitoring for the instance.
  - User data only installs Nginx and serves a simple page; no secrets.

**Rationale:**  
These settings reduce attack surface (e.g. block IMDSv1 SSRF-style attacks) and provide better observability.

---

### 4.5 CI and “shift-left” security

The GitHub Actions workflow runs on every push/PR to `main`:

1. `terraform fmt` – enforce consistent style.
2. `terraform validate` – catch configuration errors.
3. **Checkov** – scans Terraform code for misconfigurations and policy violations.
4. **tfsec** – performs additional static analysis on Terraform.

Any failing check makes the pipeline fail, preventing insecure infrastructure changes from being merged.

**Rationale:**  
This models a DevSecOps approach where infrastructure changes are validated and scanned *before* they are applied, reducing the chance of misconfigurations reaching a live environment.

---

## 5. Static analysis findings and remediation

The Terraform code was scanned with tfsec and Checkov. Initially, multiple issues were reported, including critical findings around security group exposure, metadata service configuration, disk encryption, and S3 settings.

### 5.1 Remediated issues

The following issues were addressed in code:

- **Instance metadata service (IMDS):**
  - Enforced IMDSv2 (`http_tokens = "required"`, `http_endpoint = "enabled"`).

- **Disk encryption and monitoring:**
  - Enabled encryption for the root EBS volume.
  - Enabled detailed monitoring for the EC2 instance.

- **SSH and egress controls:**
  - Restricted SSH ingress to a configurable admin CIDR instead of `0.0.0.0/0`.
  - Restricted security group egress to HTTP and HTTPS only, removing “allow all outbound”.

- **S3 bucket protection:**
  - Enabled server-side encryption (SSE-S3).
  - Added bucket public access block configuration.
  - Enabled bucket versioning to support recovery from accidental/malicious changes.

These changes cleared many high and critical findings and directly demonstrate interpretation and remediation of static analysis output.

---

### 5.2 Known acceptable risks / trade-offs

Some findings from tfsec/Checkov are intentionally accepted for this demo environment and are documented here:

- **Public HTTP (port 80) on the app security group:**
  - Required for a public demo web server.
  - In a production environment, this would typically terminate on a load balancer or be restricted further (e.g. via WAF, IP allow lists, or TLS-only endpoints).

- **Public IP for the EC2 instance and public subnet:**
  - Used to keep the example minimal and easily testable.
  - In a real deployment, the instance would likely reside in a private subnet behind a load balancer or API gateway, with NAT gateway for outbound access.

- **S3 encryption using SSE-S3 instead of a customer-managed KMS key:**
  - Chosen for simplicity in this project.
  - In a production setting, a dedicated KMS CMK with least-privilege key policies would be preferred.

- **Bucket logging and VPC Flow Logs:**
  - Not fully implemented to keep the Terraform example focused and manageable.
  - In a production environment, access logging and VPC Flow Logs would be enabled and integrated into a central monitoring platform.

- **Remaining lower-priority findings:**
  - The default VPC security group is left unmanaged, because nothing uses it.
  - S3 lifecycle rules, event notifications and cross-region replication are not configured for short-lived demo data.
  - EBS optimisation is not set explicitly on the instance.

The accepted Checkov findings are listed by ID in `.checkov.yaml`, so any new finding still fails the pipeline.

These trade-offs are acceptable for a non-production lab and are explicitly documented so that the limitations are clear.

---

## 6. Potential future improvements

If this project were extended towards a production-ready reference, the next security improvements would include:

- Moving the app instance into a **private subnet** and placing an Application Load Balancer in front of it.
- Enforcing **TLS-only** endpoints (HTTPS) and managing certificates via ACM.
- Using an **S3 logging bucket** and enabling access logging for the application bucket.
- Enabling **VPC Flow Logs** and centralising logs in a dedicated logging account or SIEM.
- Introducing **policy-as-code** (e.g. OPA/Conftest or Sentinel) to enforce organisational rules on Terraform plans.
- Using a **remote, encrypted Terraform state backend** (S3 + DynamoDB) with locked-down access and strong IAM policies.

---

## 7. Summary

This project demonstrates:

- Designing a small AWS environment with security in mind (network, IAM, encryption, hardening).
- Using static analysis tools (tfsec, Checkov) to identify misconfigurations early.
- Interpreting scanner findings, applying targeted remediations, and documenting remaining risks and trade-offs.

The combination of Terraform code, CI pipeline, and this security design document provides a concrete example of how a security engineer can bring security into the Infrastructure-as-Code and DevSecOps workflow.
