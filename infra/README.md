# Infrastructure

AWS infrastructure templates (CloudFormation / CDK placeholders).

```
infra/
├── ecs/           # ECS + Fargate task definitions, ALB
├── rds/           # RDS PostgreSQL configuration
├── lambda/        # Lambda function deployments
├── api-gateway/   # API Gateway routes
├── networking/    # VPC, Subnets, NAT Gateway
└── monitoring/    # CloudWatch, SNS alerts
```

Expand these per project as needed. See `.agent/rules/deployment.md` for the full AWS service list.
