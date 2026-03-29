# Architecture: API-First Modular Monolith

## Core Principle

Frontend and Backend are fully separated. They communicate ONLY through REST APIs.

```
[Frontend (Next.js)] --HTTP/REST--> [Backend (NestJS)] --Prisma--> [PostgreSQL]
```

## Modular Monolith

The backend is a single NestJS application containing multiple NestJS Modules.

Each business domain = one NestJS Module = one folder under `src/modules/`.

### Module Structure

```
src/modules/{name}/
├── {name}.module.ts        # @Module decorator, imports/exports
├── {name}.controller.ts    # @Controller, handles HTTP requests
├── {name}.service.ts       # @Injectable, business logic
└── dto/
    ├── create-{name}.dto.ts
    └── update-{name}.dto.ts
```

### Module Dependency Rules

- Modules communicate through NestJS dependency injection, NOT direct file imports.
- To use ServiceA from ModuleA in ModuleB:
  1. Export ServiceA in ModuleA's `@Module({ exports: [ServiceA] })`
  2. Import ModuleA in ModuleB's `@Module({ imports: [ModuleA] })`
- Do NOT import services directly from other module folders.
- When creating a new module, do NOT modify existing modules' code.

### Shared Database

All modules share one Prisma schema at `backend/app/prisma/schema.prisma`.

Organize models by module using comments:

```prisma
// --- Module: Product ---
model Product { ... }
model ProductCategory { ... }

// --- Module: Customer ---
model Customer { ... }
```

Cross-module foreign keys are allowed and encouraged (e.g., Order → Customer).

### Frontend Mirrors Backend

```
backend/app/src/modules/product/    →  frontend/app/src/app/product/
backend/app/src/modules/customer/   →  frontend/app/src/app/customer/
```
