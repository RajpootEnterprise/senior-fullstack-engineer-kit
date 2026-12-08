# CI/CD, Terraform (IaC), and AWS Core Services

## Table of Contents
1. [Overview](#1-overview)
2. [Prerequisites & Learning Path](#2-prerequisites--learning-path)
3. [Core Concepts Explained from Zero](#3-core-concepts-explained-from-zero)
4. [Deep Dive: Internals & Under the Hood](#4-deep-dive-internals--under-the-hood)
5. [Code Examples](#5-code-examples)
6. [Architecture & Flow Diagrams](#6-architecture--flow-diagrams)
7. [Real-World Usage](#7-real-world-usage)
8. [Market Standard & Best Practices](#8-market-standard--best-practices)
9. [Anti-Patterns, Common Mistakes & Troubleshooting](#9-anti-patterns-common-mistakes--troubleshooting)
10. [Performance, Security, and Scalability Considerations](#10-performance-security-and-scalability-considerations)
11. [Comparison with Alternatives](#11-comparison-with-alternatives)
12. [What's New & Upcoming](#12-whats-new--upcoming)
13. [Interview Questions (Beginner to Advanced)](#13-interview-questions-beginner-to-advanced)
14. [Hands-On Exercises & Mini Projects](#14-hands-on-exercises--mini-projects)
15. [Cheat Sheet](#15-cheat-sheet)
16. [References](#16-references)

---

## 1. Overview
**CI/CD** (GitHub Actions) automates testing and deployments; **Terraform** manages cloud infrastructure as versioned code; **AWS Core Services** (VPC, IAM, EC2/EKS, RDS, S3, SQS) form the cloud foundation.

## 2. Prerequisites & Learning Path
- **Prerequisites:** [01. Linux, Git, Docker & Kubernetes](./01-linux-git-docker-kubernetes.md).
- **Next:** [03. Monitoring, Logging, Tracing, SRE & Deployments](./03-monitoring-logging-tracing-sre-deployments.md).

## 3. Core Concepts Explained from Zero
- **Terraform:** Declarative IaC (`terraform plan` $\rightarrow$ `terraform apply`) with remote state (S3 + state locking).
- **AWS Core:** **VPC** (public/private subnets, NAT Gateway), **IAM** (least-privilege roles, no root keys), **RDS** (managed SQL), **S3** (object storage), **SQS/SNS** (messaging).

## 4. Deep Dive: Internals & Under the Hood
- **OIDC in GitHub Actions:** Authenticate GitHub Actions to AWS using short-lived OIDC tokens instead of storing static `AWS_ACCESS_KEY_ID` secrets!

## 5. Code Examples
```hcl
# Terraform: S3 Bucket with Public Access Blocked
resource "aws_s3_bucket" "assets" {
  bucket = "my-app-assets-prod"
}
resource "aws_s3_bucket_public_access_block" "assets" {
  bucket                  = aws_s3_bucket.assets.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}
```

## 6. Architecture & Flow Diagrams
```mermaid
flowchart LR
    Git[Git Push] --> CI[GitHub Actions: Test + Build + Trivy]
    CI --> ECR[Push Image to ECR]
    ECR --> CD[Deploy to EKS / ECS]
```

## 7. Real-World Usage
- Databases and app servers always live in **private subnets**; only Load Balancers live in **public subnets**.

## 8. Market Standard & Best Practices
1. Store Terraform state remotely in S3 with encryption and locking.

## 9. Anti-Patterns, Common Mistakes & Troubleshooting
- Clicking around in the AWS Console ("ClickOps") for production changes instead of Terraform.

## 10. Performance, Security, and Scalability Considerations
- Use **VPC Endpoints (Gateway)** for S3/DynamoDB so traffic stays on the AWS backbone and avoids NAT Gateway data-processing charges.

## 11. Comparison with Alternatives
| IaC Tool | Language |
| :--- | :--- |
| **Terraform / OpenTofu** | HCL (Declarative) |
| **AWS CDK / Pulumi** | TypeScript / Java / Python |

## 12. What's New & Upcoming
- **OpenTofu** (Linux Foundation) is the open-source community fork of Terraform.

## 13. Interview Questions (Beginner to Advanced)
1. **Beginner:** *Public vs Private subnet?* — Public has a route to an Internet Gateway; Private routes outbound via NAT Gateway.
2. **Intermediate:** *Why remote state in Terraform?* — Enables team collaboration and prevents concurrent state corruption via locking.
3. **Advanced:** *How do you authenticate CI/CD to AWS securely?* — OIDC federation with short-lived IAM role assumptions.

## 14. Hands-On Exercises & Mini Projects
1. Write a GitHub Actions workflow that runs `./mvnw test` and builds a Docker image on every PR.

## 15. Cheat Sheet
- **Private Subnets** for Apps/DB + **Terraform Remote State** + **OIDC CI/CD**.

## 16. References
- Terraform & AWS Well-Architected Docs
