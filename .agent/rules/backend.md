# Backend Rules: NestJS + Prisma

## Tech Stack

- **NestJS** ^11 — API framework
- **Prisma** ^6 — ORM and database client
- **PostgreSQL** — Database
- **@nestjs/swagger** — OpenAPI spec generation
- **class-validator** + **class-transformer** — DTO validation

## KISS 3-Layer Architecture

```
Controller (HTTP) → Service (Business Logic) → PrismaService (Database)
```

### Controller
- Handles HTTP requests and responses
- Uses DTOs for request validation
- Delegates all logic to Service
- MUST have OpenAPI decorators (see api-spec.md)

### Service
- Contains all business logic
- Injects `PrismaService` directly — NO repository pattern
- Uses NestJS standard exceptions (`NotFoundException`, `BadRequestException`, etc.)
- Wraps errors with context

### PrismaService
- Shared singleton that extends `PrismaClient`
- Create `src/prisma/prisma.service.ts` and `src/prisma/prisma.module.ts`
- Import `PrismaModule` in any module that needs database access

```typescript
// src/prisma/prisma.service.ts
@Injectable()
export class PrismaService extends PrismaClient implements OnModuleInit {
  async onModuleInit() {
    await this.$connect();
  }
}
```

## FORBIDDEN Patterns

- ❌ Repository pattern (generic wrappers around Prisma)
- ❌ Abstract base classes for services
- ❌ Over-engineered error handling beyond NestJS exceptions
- ❌ Modifying other modules' source files when adding a new module

## Prisma Schema Rules

- All models in one file: `backend/app/prisma/schema.prisma`
- Group models by module with comment headers
- Migrations MUST be additive: add tables/columns only, never drop
- Use `@default(cuid())` for string IDs
- Always include `createdAt` and `updatedAt` timestamps:

```prisma
model Product {
  id        String   @id @default(cuid())
  name      String
  createdAt DateTime @default(now())
  updatedAt DateTime @updatedAt
}
```

## Binary Targets (for Docker)

In `schema.prisma`:
```prisma
generator client {
  provider      = "prisma-client-js"
  binaryTargets = ["native", "linux-musl-arm64-openssl-3.0.x"]
}
```
