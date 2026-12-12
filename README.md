# ECS/RDS Environment Lab

[![CI](https://github.com/hf-monteiro/aws-tf-simple-ecs/actions/workflows/ci.yml/badge.svg)](https://github.com/hf-monteiro/aws-tf-simple-ecs/actions/workflows/ci.yml)

A Terraform lab environment showing ECS Fargate with multiple services, Aurora PostgreSQL, ECR, S3, SQS, VPC routing, security groups, and Secrets Manager integration. Everything lives in one root module, `envs/dev/`, with each service's resources written out in full rather than through modules.

## Architecture

```mermaid
flowchart TD
    Internet["Internet"] -- "HTTPS 443\n(80 redirects to 443)" --> ALB1["ALB\nService 01"] & ALB2["ALB\nService 02"] & ALB3["ALB\nService 03"]

    subgraph VPC["VPC 172.42.0.0/16"]
        subgraph Public["Public Subnets (1a · 1b · 1c)"]
            ALB1
            ALB2
            ALB3
            NAT["NAT Gateway"]
        end

        subgraph Private["Private Subnets (1a · 1b · 1c)"]
            SVC1["ECS Fargate\nService 01"]
            SVC2["ECS Fargate\nService 02"]
            SVC3["ECS Fargate\nService 03"]

            RDS1["Aurora PostgreSQL\nService 01 DB"]
            RDS2["Aurora PostgreSQL\nService 02 DB"]
            RDS3["Aurora PostgreSQL\nService 03 DB"]
        end
    end

    ALB1 --> SVC1
    ALB2 --> SVC2
    ALB3 --> SVC3

    SVC1 --> RDS1
    SVC2 --> RDS2
    SVC3 --> RDS3

    SVC1 -- "read/write" --> S3_1["S3 Bucket\nService 01"]
    SVC3 -- "read/write" --> S3_3["S3 Bucket\nService 03"]
    SVC2 -- "sqs:*" --> SQS["SQS Queue\nService 02"]

    SVC1 & SVC2 & SVC3 -- "pull image" --> ECR["ECR\none repository per service"]
    SVC1 & SVC2 & SVC3 -- "secrets in task definitions" --> SM["Secrets Manager\n(existing secrets)"]

    Private --> NAT --> Internet
```

Each service also has an S3 bucket and an SQS queue that its task role cannot use (a bucket for service 02, queues for services 01 and 03). The ALBs use an existing ACM certificate looked up by domain (`dev.example.com`). The Aurora clusters run PostgreSQL 12.8 with storage encryption, and their master credentials are read from Secrets Manager at plan time.

## Repository Structure

```
envs/dev/
├── main.tf              # Terraform settings, S3 backend, AWS provider
├── vpc.tf               # VPC, subnets, IGW, NAT gateway, route tables, security groups
├── ecs.tf               # ECS cluster, IAM roles, task definitions, services, one ALB per service
├── rds.tf               # DB subnet group and one Aurora PostgreSQL cluster per service
├── ecr.tf               # ECR repositories
├── s3.tf                # S3 buckets (one per service)
├── sqs.tf               # SQS queues (one per service)
├── vars.tf              # Variables, locals, Secrets Manager and ACM lookups
├── container-defs/      # ECS container definition JSON, one file per service
└── policy-docs/         # Task role policy templates and execution role add-ons
```

## Prerequisites

- [Terraform](https://developer.hashicorp.com/terraform/install) 1.5 or later
- [AWS CLI](https://docs.aws.amazon.com/cli/latest/userguide/getting-started-install.html) with a profile named `ExampleNewDevProfile` (used by the provider and backend in `main.tf`)
- S3 bucket `example-dev-terraform-state` for remote state
- Secrets Manager secrets `dev/example-example` (JSON keys `database_username`, `database_password`) and `dev/example-service02` (keys `DATABASE_USERNAME`, `DATABASE_PASSWORD`), plus the per-variable secrets referenced in `container-defs/`
- An issued ACM certificate for `dev.example.com`
- Container images to run: the task definitions point at `000000000000.dkr.ecr.us-east-1.amazonaws.com/example-serviceNN`, while this stack creates ECR repositories named `example-exampleNN-dev`. Update the image URIs in `container-defs/` to match the repositories you push to.

## Usage

```shell
cd envs/dev
terraform init
terraform plan
terraform apply
```

To tear down:
```shell
terraform destroy
```

## License

Released under the [MIT License](LICENSE).
