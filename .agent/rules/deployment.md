# Deployment Rules

## CI/CD Pipeline

### Branch → Environment Mapping

| Branch | Environment | Auto-deploy |
|--------|------------|-------------|
| `main` | Development | Yes — on every push |
| `prod` | Production | Yes — on merge from main |

### Workflows (`.github/workflows/`)

- `ci.yml` — Build check on every push (backend + frontend)
- `deploy.yml` — Auto-deploy after CI passes (main → dev, prod → production)

### Deploy Platform

Controlled by GitHub variable `DEPLOY_PLATFORM`:
- `railway` — Deploy to Railway
- `zeabur` — Deploy to Zeabur

Switch with: `gh variable set DEPLOY_PLATFORM --body "railway"`

### Initial Setup

Run `./scripts/setup-ci.sh` once to:
1. Choose deploy platform (Railway or Zeabur)
2. Set API tokens as GitHub secrets
3. Create and protect `prod` branch

## Environments

| Environment | Platform | Database | Purpose |
|-------------|----------|----------|---------|
| Development | localhost | Local PostgreSQL | Daily development |
| Dev (remote) | **Railway or Zeabur** | Managed PostgreSQL | CI/CD auto-deploy from `main` |
| Production | **Railway or Zeabur** | Managed PostgreSQL | CI/CD auto-deploy from `prod` |
| Future Prod | **AWS ECS + Fargate** | AWS RDS PostgreSQL | Live system |

## Railway

Config in `railway.json` for each service. Uses NIXPACKS builder.

- Backend `railway.json` runs `prisma db push` on startup
- Frontend `railway.json` copies standalone output on startup
- Use Railway internal URL for backend-to-frontend communication

## Zeabur

Zeabur auto-detects frameworks (NestJS, Next.js). No config file needed — uses `package.json` and source code to determine build steps.

## AWS Production Architecture

### Core Services
| Service | Purpose |
|---------|---------|
| ECS + Fargate | Container hosting (frontend + backend) |
| ALB | Load balancer for ECS services |
| RDS PostgreSQL | Managed database |
| API Gateway | Public REST API endpoint |
| Lambda | Event-driven adapters and consumers |

### Supporting Services
| Service | Purpose |
|---------|---------|
| MSK Serverless | Message queue |
| S3 | File storage |
| Secrets Manager | Credentials |
| CloudWatch | Logging and monitoring |
| EventBridge | Scheduled jobs |
| VPC | Network isolation |
| SNS/SQS | Alerts and dead-letter queues |

### ECS Deployment
- Backend and frontend each run as separate ECS services
- ALB routes traffic to the appropriate service
- ECR stores Docker images
- Deploy flow: `docker build` → `docker push` to ECR → ECS service update

### Lambda Functions
Located in `lambdas/`. Each Lambda is:
- A small, independent Node.js function
- Deployed separately from the main ECS services
- Used for: adapters, consumers, scheduled jobs, event processors

### Infrastructure as Code
Templates in `infra/` (CloudFormation placeholders, to be expanded per project):
- `ecs/` — Task definitions, service configs
- `rds/` — Database configuration
- `lambda/` — Lambda function configs
- `api-gateway/` — API Gateway routes
- `networking/` — VPC, subnets, NAT
- `monitoring/` — CloudWatch dashboards, SNS alerts

## API Design for AWS Compatibility

When designing APIs, keep in mind they may later sit behind API Gateway + Lambda:
- Keep handlers **stateless** (no in-memory state between requests)
- Avoid long-running requests (Lambda has 15-min timeout, but aim for < 30s)
- Use environment variables for all configuration
- Return standard HTTP status codes and JSON responses
