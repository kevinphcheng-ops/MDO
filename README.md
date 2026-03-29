# LIMO Project Base

Foundation template for all LIMO projects. Provides a deployable Modular Monolith architecture with AI IDE rules.

## Create a New Project

1. On GitHub: click **"Use this template"** → **"Create a new repository"**
2. Name your project (e.g., `MDM-v2`, `CRM-Platform`)
3. Clone and initialize:

```bash
git clone https://github.com/{org}/{project-name}.git
cd {project-name}
./scripts/init-project.sh
```

During init you choose frontend stack:
- **Next.js** — SSR/SSG, App Router, standalone Docker build
- **Vite SPA** — Client-side only, @tanstack/react-router, static nginx Docker build

Then it installs dependencies, [Vercel React Best Practices](https://skills.sh/vercel-labs/agent-skills/vercel-react-best-practices) skill, verifies builds, and sets up CI/CD.

## Quick Start

```bash
# Start both services
./scripts/dev.sh

# Or individually:
cd backend/app && npm run start:dev    # → http://localhost:3000
cd frontend/app && npm run dev         # → http://localhost:3001

# Swagger API docs: http://localhost:3000/api/docs
```

## Architecture

```
Frontend (Next.js) --/api/*--> Backend (NestJS) --Prisma--> PostgreSQL
```

- **Backend**: NestJS Modular Monolith with OpenAPI spec
- **Frontend**: Next.js (SSR) or Vite SPA (client-side) — chosen during init
- **Database**: PostgreSQL via Prisma ORM
- **CI/CD**: GitHub Actions → auto-deploy to Railway or Zeabur

## Branch Strategy

| Branch | Environment | Trigger |
|--------|------------|---------|
| `main` | Development | Auto-deploy on push |
| `prod` | Production | Auto-deploy on merge from main |

## Project Structure

```
├── AGENTS.md              # AI Rules (shared by all AI IDEs)
├── GEMINI.md              # AntiGravity IDE rules
├── CLAUDE.md              # Claude Code rules
├── .agent/rules/          # Detailed rules by topic
├── .github/workflows/     # CI/CD pipelines
├── backend/app/           # NestJS API
├── frontend/app/          # Next.js UI
├── lambdas/               # AWS Lambda functions
├── infra/                 # Infrastructure as Code
├── shared/                # Shared types
├── scripts/               # Dev, deploy, and setup scripts
└── skills/                # AI IDE skills (add-module, ontology, refactor)
```

## Adding Features

Tell your AI IDE: "Create a new {name} module" — it will follow the pattern in `backend/app/src/modules/health/`.

Or see `skills/add-module.md` for the full step-by-step.

## Ontology Data Platform (Optional)

For MDM / 數據中臺 / Master Data Management projects, run:

```bash
./scripts/init-ontology.sh
```

This generates the full Ontology module structure:
- **Ontology Core** — Object Types, Link Types, Field Definitions
- **Master Data** — Items, Customers, Suppliers (full CRUD + OpenAPI)
- **Prisma models** with cross-module relationships
- **Frontend pages** — `/ontology`, `/master-data`

See `skills/init-ontology-platform.md` for the architecture details.

## Deployment

### CI/CD (auto)
Push to `main` → CI builds → auto-deploy to dev environment.

### Switch Platform
```bash
gh variable set DEPLOY_PLATFORM --body "railway"   # or "zeabur"
```

### Docker (manual)
```bash
docker build -f backend/docker/Dockerfile .
docker build -f frontend/docker/Dockerfile .
```

### AWS (future)
See `infra/README.md` and `.agent/rules/deployment.md`.
