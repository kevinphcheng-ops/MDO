# Skill: Add a New Backend Module

Use this when adding a new business module (e.g., "product", "customer", "order").

## Steps

### 1. Create Backend Module

Create `backend/app/src/modules/{name}/` with these files:

**{name}.module.ts**
```typescript
import { Module } from '@nestjs/common';
import { PrismaModule } from '../../prisma/prisma.module';
import { {Name}Controller } from './{name}.controller';
import { {Name}Service } from './{name}.service';

@Module({
  imports: [PrismaModule],
  controllers: [{Name}Controller],
  providers: [{Name}Service],
  exports: [{Name}Service],
})
export class {Name}Module {}
```

**{name}.controller.ts** — with OpenAPI decorators:
```typescript
import { Controller, Get, Post, Body, Param, Patch, Delete } from '@nestjs/common';
import { ApiTags, ApiOperation, ApiResponse } from '@nestjs/swagger';
import { {Name}Service } from './{name}.service';
import { Create{Name}Dto } from './dto/create-{name}.dto';

@ApiTags('{Name}')
@Controller('{name}s')
export class {Name}Controller {
  constructor(private readonly service: {Name}Service) {}

  @Get()
  @ApiOperation({ summary: 'List all {name}s' })
  @ApiResponse({ status: 200, description: 'Returns {name} list' })
  findAll() {
    return this.service.findAll();
  }

  @Post()
  @ApiOperation({ summary: 'Create a {name}' })
  @ApiResponse({ status: 201, description: '{Name} created' })
  create(@Body() dto: Create{Name}Dto) {
    return this.service.create(dto);
  }

  @Get(':id')
  @ApiOperation({ summary: 'Get {name} by ID' })
  @ApiResponse({ status: 200, description: '{Name} found' })
  @ApiResponse({ status: 404, description: '{Name} not found' })
  findOne(@Param('id') id: string) {
    return this.service.findOne(id);
  }
}
```

**{name}.service.ts**:
```typescript
import { Injectable, NotFoundException } from '@nestjs/common';
import { PrismaService } from '../../prisma/prisma.service';
import { Create{Name}Dto } from './dto/create-{name}.dto';

@Injectable()
export class {Name}Service {
  constructor(private readonly prisma: PrismaService) {}

  findAll() {
    return this.prisma.{name}.findMany();
  }

  async findOne(id: string) {
    const record = await this.prisma.{name}.findUnique({ where: { id } });
    if (!record) throw new NotFoundException(`{Name} ${id} not found`);
    return record;
  }

  create(dto: Create{Name}Dto) {
    return this.prisma.{name}.create({ data: dto });
  }
}
```

**dto/create-{name}.dto.ts** — with validation and OpenAPI:
```typescript
import { ApiProperty } from '@nestjs/swagger';
import { IsString, IsNotEmpty, IsOptional } from 'class-validator';

export class Create{Name}Dto {
  @ApiProperty({ description: '{Name} name', example: 'Example' })
  @IsString()
  @IsNotEmpty()
  name: string;

  @ApiProperty({ description: 'Description', required: false })
  @IsOptional()
  @IsString()
  description?: string;
}
```

### 2. Add Prisma Model

Add to `backend/app/prisma/schema.prisma`:
```prisma
// --- Module: {Name} ---
model {Name} {
  id          String   @id @default(cuid())
  name        String
  description String?
  createdAt   DateTime @default(now())
  updatedAt   DateTime @updatedAt
}
```

### 3. Register Module

Add to `backend/app/src/app.module.ts`:
```typescript
import { {Name}Module } from './modules/{name}/{name}.module';

@Module({
  imports: [HealthModule, {Name}Module],
})
```

### 4. Verify

```bash
cd backend/app
npx prisma generate
npm run build
# Both must succeed
```

### 5. Create Frontend Page

Create `frontend/app/src/app/{name}/page.tsx` that fetches from `/api/{name}s`.
