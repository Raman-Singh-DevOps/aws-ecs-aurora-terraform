# AWS ECS + Aurora Platform (Terraform)

[![Terraform CI](https://github.com/Raman-Singh-DevOps/aws-ecs-aurora-terraform/actions/workflows/terraform.yml/badge.svg)](https://github.com/Raman-Singh-DevOps/aws-ecs-aurora-terraform/actions/workflows/terraform.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)

Infrastructure-as-Code for a 3-tier AWS web application platform, built with
reusable Terraform modules.

A public **Application Load Balancer** (protected by **AWS WAFv2**) forwards
traffic to **ECS Fargate** services running in private subnets. The services
talk to an **Aurora MySQL** cluster and a **Redis ElastiCache** cluster, also
in private subnets, with **CloudWatch** collecting container logs.

## Architecture

![Architecture diagram](docs/architecture.svg)

> The diagram above (`docs/architecture.svg`) renders on GitHub and can be
> opened in any browser or exported to PNG for slides. The same architecture is
> shown below as a Mermaid diagram for quick edits.

```mermaid
flowchart TB
    internet([🌐 Internet])

    subgraph AWS["AWS Cloud — region eu-west-1"]
        waf["🛡️ WAFv2 WebACL"]
        cw["📊 CloudWatch<br/>Log Group"]

        subgraph VPC["VPC 10.0.0.0/16"]
            subgraph PUB["Public Subnets (AZ-a / AZ-b)"]
                alb["Application<br/>Load Balancer"]
                igw["Internet Gateway"]
                nat["NAT Gateway"]
            end

            subgraph PRIV["Private Subnets (AZ-a / AZ-b)"]
                ecs["ECS Fargate<br/>Cluster · Services · Tasks"]
                ecr["ECR Repositories"]
                aurora["🗄️ Aurora MySQL<br/>Writer + Readers"]
                redis["⚡ ElastiCache Redis<br/>Replication Group"]
            end
        end
    end

    internet --> waf --> alb
    alb -->|forwards| ecs
    ecs -->|MySQL 3306| aurora
    ecs -->|Redis 6379| redis
    ecs -->|pulls images| ecr
    ecs -.->|logs| cw
    ecs -.->|egress| nat --> igw -.-> internet

    classDef edge fill:#fff3e0,stroke:#fb8c00;
    classDef data fill:#e1f5fe,stroke:#0288d1;
    class alb,ecs edge;
    class aurora,redis data;
```

**Security groups are chained** so each tier only accepts traffic from the tier
in front of it: `Internet → ALB → ECS → {Aurora, Redis}`. No database or cache
is ever reachable directly from the internet.

## Module layout

| Module | Creates |
|--------|---------|
| `networking` | VPC, public/private subnets, IGW, NAT, route tables, all security groups, the public ALB, **HTTP listener + target groups (with health checks)**, and the DB subnet group |
| `ecs` | **Task execution + task IAM roles**, ECS cluster, ECR repositories, Fargate task definitions and services **registered with the ALB target groups** |
| `rds_aurora` | Aurora MySQL cluster and instances |
| `elastic_cache` | Redis replication group (cluster mode), subnet & parameter groups |
| `waf` | WAFv2 regional WebACL + ALB association |
| `cloudwatch_log_group` | CloudWatch log group for ECS task logs |

## Request flow

`Internet → WAFv2 → ALB (HTTP :80 listener) → target group (health-checked) →
ECS Fargate service → container`. Additional services are exposed through
path-based listener rules (`/app-2/*`, …). The ECS IAM execution role lets the
agent pull from ECR and write to CloudWatch; the task role is where
application-specific permissions are attached.

## Usage

```bash
# 1. Provide your own values
cp terraform.tfvars.example terraform.tfvars
#    edit terraform.tfvars (names, sizes, CIDRs, region, ...)

# 2. Provide the DB password out-of-band (never commit it)
export TF_VAR_rds_master_password='change-me'

# 3. Standard workflow
terraform init
terraform fmt -check
terraform validate
terraform plan
terraform apply
```

## Requirements

- Terraform >= 1.5.0
- AWS provider ~> 5.0
- AWS credentials with permission to manage VPC, ECS, ECR, RDS, ElastiCache,
  ELBv2, WAFv2 and CloudWatch resources

## Design notes

- **No hardcoded secrets.** The database password is a `sensitive` variable
  supplied via `TF_VAR_rds_master_password`; `*.tfvars` and `*.tfstate` are
  gitignored.
- **Region is a variable** (`aws_region`), kept consistent across the provider,
  subnets and the ECS awslogs driver.
- **Single source of truth per resource.** ElastiCache and the DB subnet group
  are each defined in exactly one place and shared via module outputs.
- **Security-group chaining** rather than wide-open CIDR rules between tiers.
- **End-to-end request path is wired:** the ALB listener, health-checked target
  groups, the ECS service registration and the IAM roles are all created here —
  no pre-existing roles or manual listener wiring required.

## Production hardening roadmap

This stack is a complete, working core. The items below are what I would add to
take it to production — listed so the current scope is explicit.

### Security & TLS
- **HTTPS:** add an ACM certificate, a 443 listener, and an HTTP→HTTPS redirect
  (today the listener is HTTP :80 only).
- **WAF rules:** attach AWS managed rule groups (common threats, SQLi, bad
  inputs) — the WebACL currently uses a default `allow` action with no rules.
- **Encryption:** enable `storage_encrypted` on Aurora, at-rest + in-transit
  encryption and an auth token on Redis, and a KMS key on the CloudWatch group.
- **Secrets:** move the DB credentials to AWS Secrets Manager / SSM (or RDS
  managed master password) instead of a Terraform variable.

### Reliability & scale
- **Multi-AZ NAT:** one NAT gateway per AZ instead of a single shared one.
- **ECS autoscaling:** target-tracking scaling policies on CPU/memory instead of
  a fixed desired count.
- **Aurora durability:** set `backup_retention_period`, `deletion_protection`,
  and remove `skip_final_snapshot` for production clusters.

### Operations
- **Remote state:** an S3 backend with DynamoDB state locking (state is local
  today).
- **VPC endpoints:** for ECR, S3 and CloudWatch to keep image pulls and logs off
  the NAT path (cheaper and more private).
- **Observability:** CloudWatch alarms, Container Insights, and ALB access logs
  to S3.
- **DNS & multi-environment:** Route 53 records and per-environment workspaces /
  tfvars (dev / staging / prod).
