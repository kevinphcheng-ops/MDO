# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

Read `AGENTS.md` first — it contains the core architecture rules shared with AntiGravity IDE.

## Build & Run Commands

```bash
# Backend
cd backend/app && npm install
cd backend/app && npm run start:dev          # Dev server with watch
cd backend/app && npm run build              # Production build
cd backend/app && npx prisma generate        # Generate Prisma client
cd backend/app && npx prisma db push         # Push schema to DB
cd backend/app && npm test                   # Unit tests
cd backend/app && npm run test:e2e           # E2E tests

# Frontend
cd frontend/app && npm install
cd frontend/app && npm run dev               # Dev server (Turbopack)
cd frontend/app && npm run build             # Production build

# Docker
docker build -f backend/docker/Dockerfile .   # Build backend image
docker build -f frontend/docker/Dockerfile .  # Build frontend image

# Both
./scripts/dev.sh                              # Start both services
```

## Frontend Performance Skill

Vercel React Best Practices is installed via `init-project.sh`. Rules are in `.agents/skills/vercel-react-best-practices/`.

## Architecture

**Modular Monolith** — one NestJS app with multiple NestJS Modules, one shared Prisma schema.

```
backend/app/src/modules/{name}/   → NestJS module (controller + service + dto)
frontend/app/src/app/{name}/      → Next.js pages (mirrors backend modules)
backend/app/prisma/schema.prisma  → All database models
```

Reference pattern: `backend/app/src/modules/health/`

## Key Constraints

- All APIs must have OpenAPI/Swagger decorators (`@nestjs/swagger`)
- Swagger UI available at `/api/docs`
- Frontend proxies `/api/*` to backend via Next.js rewrites
- No localStorage as data store — all data via backend API
- Docker builds must pass after every change

## CI/CD

```bash
# Setup (run once after cloning)
./scripts/setup-ci.sh                          # Interactive: set secrets, branch protection

# Switch deploy platform
gh variable set DEPLOY_PLATFORM --body "railway"   # or "zeabur"
```

- CI runs on every push (backend + frontend build check)
- Auto-deploy on push to `main` (dev) or `prod` (production)
- Workflows: `.github/workflows/ci.yml`, `.github/workflows/deploy.yml`

## Deployment

- **Dev**: Push to `main` → auto-deploy to Railway/Zeabur dev environment
- **Prod**: Merge `main` → `prod` → auto-deploy to Railway/Zeabur prod environment
- **Future**: AWS ECS + Fargate (see `infra/`)

## Branch Rules

- `main` = development, `prod` = production
- Never push directly to `prod` — only merge from `main`

## Ontology Data Platform (Optional)

To upgrade this project into an Ontology/MDM data platform:

```bash
./scripts/init-ontology.sh    # One-command setup: creates modules, prisma models, frontend pages
```

See `skills/init-ontology-platform.md` for the full architecture description.
