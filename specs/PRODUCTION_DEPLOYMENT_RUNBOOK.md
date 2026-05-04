# Production Deployment Runbook

This runbook provides a general guide for deploying WannaBeats to production.

## Overview

Deploy the backend to a production environment with managed database, cache, and asset storage.

## Recommended Stack

- Compute: AWS ECS Fargate
- Database: AWS RDS PostgreSQL
- Cache: AWS ElastiCache for Redis
- Asset storage/CDN: AWS S3 + CloudFront
- DNS/TLS: Route 53 + AWS Certificate Manager
- Secrets: AWS Secrets Manager
- Logs/metrics: CloudWatch

## Prerequisites

### Local Tooling
Install and verify:
```bash
aws --version
docker --version
node --version
npm --version
curl --version
jq --version
```

### AWS Account Setup
1. Create AWS account.
2. Secure root user with MFA.
3. Create IAM admin access.
4. Set up budget alerts.
5. Choose a production region (e.g., us-east-1).

Validate access:
```bash
aws configure --profile wannabeats-prod
aws sts get-caller-identity --profile wannabeats-prod
```

Set environment variables:
```bash
export AWS_PROFILE=wannabeats-prod
export AWS_REGION=us-east-1
export APP_NAME=wannabeats
export ENV_NAME=prod
export AWS_ACCOUNT_ID=$(aws sts get-caller-identity --profile "$AWS_PROFILE" --query Account --output text)
```

## Deployment Steps

### Networking (VPC)
Create VPC with:
- 2 public subnets (for ALB)
- 2 private subnets (for ECS/RDS/Redis)
- Internet gateway + route tables
- NAT gateway

Validation:
```bash
aws ec2 describe-vpcs --filters Name=tag:Name,Values="$APP_NAME-$ENV_NAME-vpc" --query 'Vpcs[0].VpcId' --output text
```

### Database (RDS PostgreSQL)
Provision managed PostgreSQL with automated backups.

### Cache (ElastiCache Redis)
Provision managed Redis.

### Asset Storage (S3 + CloudFront)
Configure S3 bucket and CloudFront distribution for audio assets.

### Backend Deployment (ECS Fargate)
1. Build and push Docker image to ECR.
2. Create ECS cluster, task definition, and service.
3. Configure ALB for internet-facing access.

Validation:
```bash
curl -f https://<API_DOMAIN>/api/v1/health
```

### Secrets Management
Store secrets in AWS Secrets Manager.

### Mobile Configuration
Update mobile app config to point to production API/WebSocket endpoints.

## Validation Checks

- API health endpoint returns 200.
- Database and cache are reachable.
- S3/CloudFront configured.
- Mobile can authenticate and play.

## Rollback

If issues arise, rollback to previous task definition revision.
