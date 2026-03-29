# Skill: Refactor Existing Project to LIMO Base Structure

Use this when converting an existing project (e.g., a frontend-only app) into the LIMO Base architecture.

## Assessment

1. Identify the existing tech stack (React/Vite? Next.js? Express? No backend?)
2. List all data entities and their relationships
3. Identify all localStorage/mock data usage → these become Prisma models
4. List all API calls (if any) → these become NestJS controllers

## Migration Steps

### Step 1: Backend Setup

1. Copy `backend/` from LIMO Base Template
2. Run `cd backend/app && npm install`
3. For each data entity in the existing project:
   - Add a Prisma model to `schema.prisma`
   - Create a NestJS module with controller, service, DTOs (see `skills/add-module.md`)
   - Add OpenAPI decorators to all endpoints

### Step 2: Database Migration

1. Convert mock/localStorage data to Prisma seed script (`prisma/seed.ts`)
2. Run `npx prisma db push` to create tables
3. Run `npx tsx prisma/seed.ts` to populate initial data

### Step 3: Frontend Migration

1. Replace all `localStorage.getItem/setItem` calls with `axios` API calls
2. Replace hardcoded data with API responses
3. If using Vite: migrate to Next.js App Router, or keep as SPA and adjust frontend/docker/Dockerfile
4. Ensure all styles use TailwindCSS (replace CSS modules or inline styles)

### Step 4: Docker Verification

```bash
docker build -f backend/docker/Dockerfile .
docker build -f frontend/docker/Dockerfile .
```

Both MUST pass.

### Step 5: Railway Deployment

1. Set up Railway project with PostgreSQL
2. Configure environment variables
3. Deploy backend first, then frontend
4. Verify Swagger UI at `/api/docs`
5. Verify frontend connects to backend API

## Common Pitfalls

- Forgetting to add `binaryTargets` in Prisma schema → Docker build fails
- Missing `.dockerignore` → node_modules from macOS breaks Linux container
- Frontend still calling localStorage after migration → data not persisted
- Missing OpenAPI decorators → API undocumented
