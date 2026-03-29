# AGENTS.md — Core Rules

This file is read by ALL AI IDEs (AntiGravity, Claude Code). Follow every rule strictly.

## Architecture: API-First Modular Monolith

### ABSOLUTE RULES (violations = broken deployment)

1. **Frontend MUST NOT store data locally.** No localStorage, sessionStorage, or IndexedDB as a database. All persistent data goes through Backend REST APIs.
2. **Every API endpoint MUST have OpenAPI decorators.** Controller methods require `@ApiTags`, `@ApiOperation`, `@ApiResponse`. DTOs require `@ApiProperty` on every field.
3. **Frontend talks to Backend ONLY via REST API.** Frontend uses `axios` to call `/api/*` endpoints. Never import backend code directly.
4. **Docker build MUST pass.** After any code change, verify `docker build` succeeds before committing.
5. **One Prisma schema, one database.** All modules share `backend/app/prisma/schema.prisma`. No separate databases per module.

### Project Structure

```
backend/app/src/modules/{module-name}/
  ├── {name}.module.ts       # NestJS Module
  ├── {name}.controller.ts   # API endpoints (with OpenAPI decorators)
  ├── {name}.service.ts      # Business logic (inject PrismaService)
  └── dto/                   # Request/Response DTOs (with @ApiProperty)
```

- See `backend/app/src/modules/health/` as the reference pattern.
- Frontend features in `frontend/app/src/app/{module-name}/` should mirror backend modules.

### Backend Rules (KISS 3-Layer)

- **Controller** → receives HTTP, validates with DTO, delegates to Service
- **Service** → business logic, injects PrismaService directly
- **FORBIDDEN**: Repository pattern, generic wrappers around Prisma

### Frontend Rules

- Use TailwindCSS for all styling. No hardcoded hex/rgb colors.
- Use `axios` for API calls. Base URL comes from environment.
- State management: `zustand` for global state, React state/context for local.

### Adding a New Module

1. Create `backend/app/src/modules/{name}/` with controller, service, module, dto/
2. Add models to `backend/app/prisma/schema.prisma` (in a clearly commented section)
3. Import the new module in `backend/app/src/app.module.ts`
4. Run `npx prisma generate` and verify `npm run build` passes
5. Create matching frontend page in `frontend/app/src/app/{name}/`

### Environment Variables

Single codebase, multiple environments via `.env`:
- `DATABASE_URL` — PostgreSQL connection
- `PORT` — Backend port (default: 3000)
- `BACKEND_URL` — Used by frontend for API proxy
- `NODE_ENV` — development / staging / production

See `.env.example` for all variables.

### Git Branch Rules

| Branch | Purpose | Rules |
|--------|---------|-------|
| `main` | Development environment | CI auto-runs on push. Auto-deploys to dev. |
| `prod` | Production environment | **NEVER push directly.** Only merge from `main`. |
| `feature/*` | New features | Create from `main`, merge back to `main`. |
| `fix/*` | Bug fixes | Create from `main`, merge back to `main`. |

- **NEVER push directly to `prod`**. Always merge from `main`.
- When developing a new feature, create a branch: `git checkout -b feature/{name}`
- After development, push and merge to `main`.
