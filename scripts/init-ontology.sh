#!/bin/bash
set -e

echo "=== Initialize Ontology Data Platform ==="
echo ""
echo "This will create the Ontology module structure:"
echo "  - PrismaService (shared DB access)"
echo "  - Ontology Core (ObjectType, LinkType, FieldDefinition)"
echo "  - Master Data (Items, Customers, Suppliers)"
echo "  - Prisma schema with all models"
echo "  - Frontend placeholder pages"
echo "  - Ontology-specific AI rules"
echo ""

BACKEND="backend/app/src"
PRISMA="backend/app/prisma"
FRONTEND="frontend/app/src/app"

# ============================================================
# 1. PrismaService (shared DB access)
# ============================================================
echo "Creating PrismaService..."
mkdir -p "$BACKEND/prisma"

cat > "$BACKEND/prisma/prisma.service.ts" << 'TSEOF'
import { Injectable, OnModuleInit, Logger } from '@nestjs/common';
import { PrismaClient } from '@prisma/client';

@Injectable()
export class PrismaService extends PrismaClient implements OnModuleInit {
  private readonly logger = new Logger(PrismaService.name);

  async onModuleInit() {
    try {
      await this.$connect();
      this.logger.log('Database connected');
    } catch (error) {
      this.logger.warn('Database connection failed. Set DATABASE_URL in .env to enable database features.');
    }
  }
}
TSEOF

cat > "$BACKEND/prisma/prisma.module.ts" << 'TSEOF'
import { Global, Module } from '@nestjs/common';
import { PrismaService } from './prisma.service';

@Global()
@Module({
  providers: [PrismaService],
  exports: [PrismaService],
})
export class PrismaModule {}
TSEOF

# ============================================================
# 2. Ontology Core Module
# ============================================================
echo "Creating Ontology Core module..."
mkdir -p "$BACKEND/modules/ontology/dto"

cat > "$BACKEND/modules/ontology/ontology.module.ts" << 'TSEOF'
import { Module } from '@nestjs/common';
import { OntologyController } from './ontology.controller';
import { OntologyService } from './ontology.service';

@Module({
  controllers: [OntologyController],
  providers: [OntologyService],
  exports: [OntologyService],
})
export class OntologyModule {}
TSEOF

cat > "$BACKEND/modules/ontology/ontology.controller.ts" << 'TSEOF'
import { Controller, Get, Post, Body, Param, Patch, Delete } from '@nestjs/common';
import { ApiTags, ApiOperation, ApiResponse } from '@nestjs/swagger';
import { OntologyService } from './ontology.service';
import { CreateObjectTypeDto } from './dto/create-object-type.dto';
import { UpdateObjectTypeDto } from './dto/update-object-type.dto';

@ApiTags('Ontology — Object Types')
@Controller('ontology/object-types')
export class OntologyController {
  constructor(private readonly service: OntologyService) {}

  @Get()
  @ApiOperation({ summary: 'List all object types' })
  @ApiResponse({ status: 200, description: 'Returns object type list' })
  findAll() {
    return this.service.findAllObjectTypes();
  }

  @Post()
  @ApiOperation({ summary: 'Create an object type' })
  @ApiResponse({ status: 201, description: 'Object type created' })
  create(@Body() dto: CreateObjectTypeDto) {
    return this.service.createObjectType(dto);
  }

  @Get(':id')
  @ApiOperation({ summary: 'Get object type by ID' })
  @ApiResponse({ status: 200, description: 'Object type found' })
  @ApiResponse({ status: 404, description: 'Object type not found' })
  findOne(@Param('id') id: string) {
    return this.service.findOneObjectType(id);
  }

  @Patch(':id')
  @ApiOperation({ summary: 'Update an object type' })
  @ApiResponse({ status: 200, description: 'Object type updated' })
  update(@Param('id') id: string, @Body() dto: UpdateObjectTypeDto) {
    return this.service.updateObjectType(id, dto);
  }

  @Delete(':id')
  @ApiOperation({ summary: 'Delete an object type' })
  @ApiResponse({ status: 200, description: 'Object type deleted' })
  remove(@Param('id') id: string) {
    return this.service.removeObjectType(id);
  }
}
TSEOF

cat > "$BACKEND/modules/ontology/ontology.service.ts" << 'TSEOF'
import { Injectable, NotFoundException } from '@nestjs/common';
import { PrismaService } from '../../prisma/prisma.service';
import { CreateObjectTypeDto } from './dto/create-object-type.dto';
import { UpdateObjectTypeDto } from './dto/update-object-type.dto';

@Injectable()
export class OntologyService {
  constructor(private readonly prisma: PrismaService) {}

  findAllObjectTypes() {
    return this.prisma.objectType.findMany({ include: { fields: true } });
  }

  async findOneObjectType(id: string) {
    const record = await this.prisma.objectType.findUnique({
      where: { id },
      include: { fields: true },
    });
    if (!record) throw new NotFoundException(`ObjectType ${id} not found`);
    return record;
  }

  createObjectType(dto: CreateObjectTypeDto) {
    return this.prisma.objectType.create({ data: dto });
  }

  async updateObjectType(id: string, dto: UpdateObjectTypeDto) {
    await this.findOneObjectType(id);
    return this.prisma.objectType.update({ where: { id }, data: dto });
  }

  async removeObjectType(id: string) {
    await this.findOneObjectType(id);
    return this.prisma.objectType.delete({ where: { id } });
  }
}
TSEOF

cat > "$BACKEND/modules/ontology/dto/create-object-type.dto.ts" << 'TSEOF'
import { ApiProperty } from '@nestjs/swagger';
import { IsString, IsNotEmpty, IsOptional } from 'class-validator';

export class CreateObjectTypeDto {
  @ApiProperty({ description: 'Object type name (machine-readable)', example: 'product' })
  @IsString()
  @IsNotEmpty()
  name: string;

  @ApiProperty({ description: 'Display name', example: 'Product' })
  @IsString()
  @IsNotEmpty()
  displayName: string;

  @ApiProperty({ description: 'Description', required: false })
  @IsOptional()
  @IsString()
  description?: string;
}
TSEOF

cat > "$BACKEND/modules/ontology/dto/update-object-type.dto.ts" << 'TSEOF'
import { PartialType } from '@nestjs/swagger';
import { CreateObjectTypeDto } from './create-object-type.dto';

export class UpdateObjectTypeDto extends PartialType(CreateObjectTypeDto) {}
TSEOF

# ============================================================
# 3. Master Data — Items Module
# ============================================================
echo "Creating Master Data modules..."
mkdir -p "$BACKEND/modules/master-data/items/dto"

cat > "$BACKEND/modules/master-data/items/items.module.ts" << 'TSEOF'
import { Module } from '@nestjs/common';
import { ItemsController } from './items.controller';
import { ItemsService } from './items.service';

@Module({
  controllers: [ItemsController],
  providers: [ItemsService],
  exports: [ItemsService],
})
export class ItemsModule {}
TSEOF

cat > "$BACKEND/modules/master-data/items/items.controller.ts" << 'TSEOF'
import { Controller, Get, Post, Body, Param, Patch, Delete } from '@nestjs/common';
import { ApiTags, ApiOperation, ApiResponse } from '@nestjs/swagger';
import { ItemsService } from './items.service';
import { CreateItemDto } from './dto/create-item.dto';
import { UpdateItemDto } from './dto/update-item.dto';

@ApiTags('Master Data — Items')
@Controller('master-data/items')
export class ItemsController {
  constructor(private readonly service: ItemsService) {}

  @Get()
  @ApiOperation({ summary: 'List all items' })
  @ApiResponse({ status: 200, description: 'Returns item list' })
  findAll() {
    return this.service.findAll();
  }

  @Post()
  @ApiOperation({ summary: 'Create an item' })
  @ApiResponse({ status: 201, description: 'Item created' })
  create(@Body() dto: CreateItemDto) {
    return this.service.create(dto);
  }

  @Get(':id')
  @ApiOperation({ summary: 'Get item by ID' })
  @ApiResponse({ status: 200, description: 'Item found' })
  @ApiResponse({ status: 404, description: 'Item not found' })
  findOne(@Param('id') id: string) {
    return this.service.findOne(id);
  }

  @Patch(':id')
  @ApiOperation({ summary: 'Update an item' })
  update(@Param('id') id: string, @Body() dto: UpdateItemDto) {
    return this.service.update(id, dto);
  }

  @Delete(':id')
  @ApiOperation({ summary: 'Delete an item' })
  remove(@Param('id') id: string) {
    return this.service.remove(id);
  }
}
TSEOF

cat > "$BACKEND/modules/master-data/items/items.service.ts" << 'TSEOF'
import { Injectable, NotFoundException } from '@nestjs/common';
import { PrismaService } from '../../../prisma/prisma.service';
import { CreateItemDto } from './dto/create-item.dto';
import { UpdateItemDto } from './dto/update-item.dto';

@Injectable()
export class ItemsService {
  constructor(private readonly prisma: PrismaService) {}

  findAll() {
    return this.prisma.item.findMany();
  }

  async findOne(id: string) {
    const record = await this.prisma.item.findUnique({ where: { id } });
    if (!record) throw new NotFoundException(`Item ${id} not found`);
    return record;
  }

  create(dto: CreateItemDto) {
    return this.prisma.item.create({ data: dto });
  }

  async update(id: string, dto: UpdateItemDto) {
    await this.findOne(id);
    return this.prisma.item.update({ where: { id }, data: dto });
  }

  async remove(id: string) {
    await this.findOne(id);
    return this.prisma.item.delete({ where: { id } });
  }
}
TSEOF

cat > "$BACKEND/modules/master-data/items/dto/create-item.dto.ts" << 'TSEOF'
import { ApiProperty } from '@nestjs/swagger';
import { IsString, IsNotEmpty, IsOptional, IsEnum, IsNumber, Min } from 'class-validator';

export class CreateItemDto {
  @ApiProperty({ description: 'Item code', example: 'ITEM-001' })
  @IsString()
  @IsNotEmpty()
  code: string;

  @ApiProperty({ description: 'Item name', example: 'Steel Frame' })
  @IsString()
  @IsNotEmpty()
  name: string;

  @ApiProperty({ description: 'Description', required: false })
  @IsOptional()
  @IsString()
  description?: string;

  @ApiProperty({ description: 'Item type', enum: ['Material', 'Product', 'SemiFinished'], example: 'Material' })
  @IsEnum(['Material', 'Product', 'SemiFinished'])
  type: string;

  @ApiProperty({ description: 'Unit of measure', example: 'PCS' })
  @IsString()
  @IsNotEmpty()
  uom: string;
}
TSEOF

cat > "$BACKEND/modules/master-data/items/dto/update-item.dto.ts" << 'TSEOF'
import { PartialType } from '@nestjs/swagger';
import { CreateItemDto } from './create-item.dto';

export class UpdateItemDto extends PartialType(CreateItemDto) {}
TSEOF

# ============================================================
# 4. Master Data — Customers Module
# ============================================================
mkdir -p "$BACKEND/modules/master-data/customers/dto"

cat > "$BACKEND/modules/master-data/customers/customers.module.ts" << 'TSEOF'
import { Module } from '@nestjs/common';
import { CustomersController } from './customers.controller';
import { CustomersService } from './customers.service';

@Module({
  controllers: [CustomersController],
  providers: [CustomersService],
  exports: [CustomersService],
})
export class CustomersModule {}
TSEOF

cat > "$BACKEND/modules/master-data/customers/customers.controller.ts" << 'TSEOF'
import { Controller, Get, Post, Body, Param, Patch, Delete } from '@nestjs/common';
import { ApiTags, ApiOperation, ApiResponse } from '@nestjs/swagger';
import { CustomersService } from './customers.service';
import { CreateCustomerDto } from './dto/create-customer.dto';
import { UpdateCustomerDto } from './dto/update-customer.dto';

@ApiTags('Master Data — Customers')
@Controller('master-data/customers')
export class CustomersController {
  constructor(private readonly service: CustomersService) {}

  @Get()
  @ApiOperation({ summary: 'List all customers' })
  @ApiResponse({ status: 200, description: 'Returns customer list' })
  findAll() { return this.service.findAll(); }

  @Post()
  @ApiOperation({ summary: 'Create a customer' })
  @ApiResponse({ status: 201, description: 'Customer created' })
  create(@Body() dto: CreateCustomerDto) { return this.service.create(dto); }

  @Get(':id')
  @ApiOperation({ summary: 'Get customer by ID' })
  @ApiResponse({ status: 200 })
  @ApiResponse({ status: 404, description: 'Customer not found' })
  findOne(@Param('id') id: string) { return this.service.findOne(id); }

  @Patch(':id')
  @ApiOperation({ summary: 'Update a customer' })
  update(@Param('id') id: string, @Body() dto: UpdateCustomerDto) { return this.service.update(id, dto); }

  @Delete(':id')
  @ApiOperation({ summary: 'Delete a customer' })
  remove(@Param('id') id: string) { return this.service.remove(id); }
}
TSEOF

cat > "$BACKEND/modules/master-data/customers/customers.service.ts" << 'TSEOF'
import { Injectable, NotFoundException } from '@nestjs/common';
import { PrismaService } from '../../../prisma/prisma.service';
import { CreateCustomerDto } from './dto/create-customer.dto';
import { UpdateCustomerDto } from './dto/update-customer.dto';

@Injectable()
export class CustomersService {
  constructor(private readonly prisma: PrismaService) {}
  findAll() { return this.prisma.customer.findMany(); }
  async findOne(id: string) {
    const r = await this.prisma.customer.findUnique({ where: { id } });
    if (!r) throw new NotFoundException(`Customer ${id} not found`);
    return r;
  }
  create(dto: CreateCustomerDto) { return this.prisma.customer.create({ data: dto }); }
  async update(id: string, dto: UpdateCustomerDto) { await this.findOne(id); return this.prisma.customer.update({ where: { id }, data: dto }); }
  async remove(id: string) { await this.findOne(id); return this.prisma.customer.delete({ where: { id } }); }
}
TSEOF

cat > "$BACKEND/modules/master-data/customers/dto/create-customer.dto.ts" << 'TSEOF'
import { ApiProperty } from '@nestjs/swagger';
import { IsString, IsNotEmpty, IsOptional, IsEmail } from 'class-validator';

export class CreateCustomerDto {
  @ApiProperty({ description: 'Customer code', example: 'CUST-001' })
  @IsString() @IsNotEmpty()
  code: string;

  @ApiProperty({ description: 'Customer name', example: 'Acme Corp' })
  @IsString() @IsNotEmpty()
  name: string;

  @ApiProperty({ description: 'Contact email', required: false })
  @IsOptional() @IsEmail()
  email?: string;

  @ApiProperty({ description: 'Phone', required: false })
  @IsOptional() @IsString()
  phone?: string;

  @ApiProperty({ description: 'Address', required: false })
  @IsOptional() @IsString()
  address?: string;
}
TSEOF

cat > "$BACKEND/modules/master-data/customers/dto/update-customer.dto.ts" << 'TSEOF'
import { PartialType } from '@nestjs/swagger';
import { CreateCustomerDto } from './create-customer.dto';
export class UpdateCustomerDto extends PartialType(CreateCustomerDto) {}
TSEOF

# ============================================================
# 5. Master Data — Suppliers Module
# ============================================================
mkdir -p "$BACKEND/modules/master-data/suppliers/dto"

cat > "$BACKEND/modules/master-data/suppliers/suppliers.module.ts" << 'TSEOF'
import { Module } from '@nestjs/common';
import { SuppliersController } from './suppliers.controller';
import { SuppliersService } from './suppliers.service';

@Module({
  controllers: [SuppliersController],
  providers: [SuppliersService],
  exports: [SuppliersService],
})
export class SuppliersModule {}
TSEOF

cat > "$BACKEND/modules/master-data/suppliers/suppliers.controller.ts" << 'TSEOF'
import { Controller, Get, Post, Body, Param, Patch, Delete } from '@nestjs/common';
import { ApiTags, ApiOperation, ApiResponse } from '@nestjs/swagger';
import { SuppliersService } from './suppliers.service';
import { CreateSupplierDto } from './dto/create-supplier.dto';
import { UpdateSupplierDto } from './dto/update-supplier.dto';

@ApiTags('Master Data — Suppliers')
@Controller('master-data/suppliers')
export class SuppliersController {
  constructor(private readonly service: SuppliersService) {}

  @Get()
  @ApiOperation({ summary: 'List all suppliers' })
  @ApiResponse({ status: 200, description: 'Returns supplier list' })
  findAll() { return this.service.findAll(); }

  @Post()
  @ApiOperation({ summary: 'Create a supplier' })
  @ApiResponse({ status: 201, description: 'Supplier created' })
  create(@Body() dto: CreateSupplierDto) { return this.service.create(dto); }

  @Get(':id')
  @ApiOperation({ summary: 'Get supplier by ID' })
  @ApiResponse({ status: 200 })
  @ApiResponse({ status: 404, description: 'Supplier not found' })
  findOne(@Param('id') id: string) { return this.service.findOne(id); }

  @Patch(':id')
  @ApiOperation({ summary: 'Update a supplier' })
  update(@Param('id') id: string, @Body() dto: UpdateSupplierDto) { return this.service.update(id, dto); }

  @Delete(':id')
  @ApiOperation({ summary: 'Delete a supplier' })
  remove(@Param('id') id: string) { return this.service.remove(id); }
}
TSEOF

cat > "$BACKEND/modules/master-data/suppliers/suppliers.service.ts" << 'TSEOF'
import { Injectable, NotFoundException } from '@nestjs/common';
import { PrismaService } from '../../../prisma/prisma.service';
import { CreateSupplierDto } from './dto/create-supplier.dto';
import { UpdateSupplierDto } from './dto/update-supplier.dto';

@Injectable()
export class SuppliersService {
  constructor(private readonly prisma: PrismaService) {}
  findAll() { return this.prisma.supplier.findMany(); }
  async findOne(id: string) {
    const r = await this.prisma.supplier.findUnique({ where: { id } });
    if (!r) throw new NotFoundException(`Supplier ${id} not found`);
    return r;
  }
  create(dto: CreateSupplierDto) { return this.prisma.supplier.create({ data: dto }); }
  async update(id: string, dto: UpdateSupplierDto) { await this.findOne(id); return this.prisma.supplier.update({ where: { id }, data: dto }); }
  async remove(id: string) { await this.findOne(id); return this.prisma.supplier.delete({ where: { id } }); }
}
TSEOF

cat > "$BACKEND/modules/master-data/suppliers/dto/create-supplier.dto.ts" << 'TSEOF'
import { ApiProperty } from '@nestjs/swagger';
import { IsString, IsNotEmpty, IsOptional, IsEmail } from 'class-validator';

export class CreateSupplierDto {
  @ApiProperty({ description: 'Supplier code', example: 'SUP-001' })
  @IsString() @IsNotEmpty()
  code: string;

  @ApiProperty({ description: 'Supplier name', example: 'Global Parts Inc' })
  @IsString() @IsNotEmpty()
  name: string;

  @ApiProperty({ description: 'Contact email', required: false })
  @IsOptional() @IsEmail()
  email?: string;

  @ApiProperty({ description: 'Phone', required: false })
  @IsOptional() @IsString()
  phone?: string;

  @ApiProperty({ description: 'Address', required: false })
  @IsOptional() @IsString()
  address?: string;
}
TSEOF

cat > "$BACKEND/modules/master-data/suppliers/dto/update-supplier.dto.ts" << 'TSEOF'
import { PartialType } from '@nestjs/swagger';
import { CreateSupplierDto } from './create-supplier.dto';
export class UpdateSupplierDto extends PartialType(CreateSupplierDto) {}
TSEOF

# ============================================================
# 6. Update app.module.ts
# ============================================================
echo "Updating app.module.ts..."

cat > "$BACKEND/app.module.ts" << 'TSEOF'
import { Module } from '@nestjs/common';
import { PrismaModule } from './prisma/prisma.module';
import { HealthModule } from './modules/health/health.module';
import { OntologyModule } from './modules/ontology/ontology.module';
import { ItemsModule } from './modules/master-data/items/items.module';
import { CustomersModule } from './modules/master-data/customers/customers.module';
import { SuppliersModule } from './modules/master-data/suppliers/suppliers.module';

@Module({
  imports: [
    PrismaModule,
    HealthModule,
    OntologyModule,
    ItemsModule,
    CustomersModule,
    SuppliersModule,
  ],
})
export class AppModule {}
TSEOF

# ============================================================
# 7. Update Prisma Schema
# ============================================================
echo "Updating Prisma schema..."

cat > "$PRISMA/schema.prisma" << 'PRISMAEOF'
generator client {
  provider      = "prisma-client-js"
  binaryTargets = ["native", "linux-musl-arm64-openssl-3.0.x"]
}

datasource db {
  provider = "postgresql"
  url      = env("DATABASE_URL")
}

// ============================================
// --- Module: Ontology Core ---
// ============================================

model ObjectType {
  id          String   @id @default(cuid())
  name        String   @unique
  displayName String
  description String?
  status      String   @default("Active")
  fields      FieldDefinition[]
  createdAt   DateTime @default(now())
  updatedAt   DateTime @updatedAt
}

model FieldDefinition {
  id           String     @id @default(cuid())
  objectType   ObjectType @relation(fields: [objectTypeId], references: [id], onDelete: Cascade)
  objectTypeId String
  name         String
  displayName  String
  fieldType    String     // Text, Number, Select, Date, Boolean
  required     Boolean    @default(false)
  defaultValue String?
  options      String?    // JSON string for Select options
  sortOrder    Int        @default(0)
  createdAt    DateTime   @default(now())
  updatedAt    DateTime   @updatedAt

  @@unique([objectTypeId, name])
}

model LinkType {
  id            String   @id @default(cuid())
  name          String   @unique
  displayName   String
  sourceType    String   // ObjectType name
  targetType    String   // ObjectType name
  cardinality   String   @default("one-to-many") // one-to-one, one-to-many, many-to-many
  description   String?
  createdAt     DateTime @default(now())
  updatedAt     DateTime @updatedAt
}

// ============================================
// --- Module: Master Data — Items ---
// ============================================

model Item {
  id          String   @id @default(cuid())
  code        String   @unique
  name        String
  description String?
  type        String   @default("Material") // Material, Product, SemiFinished
  status      String   @default("Active")
  uom         String   @default("PCS")
  supplierId  String?
  supplier    Supplier? @relation(fields: [supplierId], references: [id])
  createdAt   DateTime @default(now())
  updatedAt   DateTime @updatedAt
}

// ============================================
// --- Module: Master Data — Customers ---
// ============================================

model Customer {
  id        String   @id @default(cuid())
  code      String   @unique
  name      String
  email     String?
  phone     String?
  address   String?
  status    String   @default("Active")
  createdAt DateTime @default(now())
  updatedAt DateTime @updatedAt
}

// ============================================
// --- Module: Master Data — Suppliers ---
// ============================================

model Supplier {
  id        String   @id @default(cuid())
  code      String   @unique
  name      String
  email     String?
  phone     String?
  address   String?
  status    String   @default("Active")
  items     Item[]
  createdAt DateTime @default(now())
  updatedAt DateTime @updatedAt
}
PRISMAEOF

# ============================================================
# 8. Frontend placeholder pages
# ============================================================
echo "Creating frontend pages..."
mkdir -p "$FRONTEND/ontology" "$FRONTEND/master-data"

cat > "$FRONTEND/ontology/page.tsx" << 'TSXEOF'
'use client';

import { useEffect, useState } from 'react';
import axios from 'axios';

export default function OntologyPage() {
  const [objectTypes, setObjectTypes] = useState<any[]>([]);

  useEffect(() => {
    axios.get('/api/ontology/object-types').then(r => setObjectTypes(r.data)).catch(() => {});
  }, []);

  return (
    <main className="p-8 max-w-4xl mx-auto">
      <h1 className="text-3xl font-bold mb-6">Ontology — Object Types</h1>
      <div className="space-y-4">
        {objectTypes.length === 0 && <p className="text-neutral-500">No object types yet. Create one via the API.</p>}
        {objectTypes.map((ot: any) => (
          <div key={ot.id} className="border rounded-lg p-4">
            <h2 className="text-lg font-semibold">{ot.displayName}</h2>
            <p className="text-sm text-neutral-600">{ot.name} — {ot.description || 'No description'}</p>
            <p className="text-xs text-neutral-400 mt-1">{ot.fields?.length || 0} fields</p>
          </div>
        ))}
      </div>
    </main>
  );
}
TSXEOF

cat > "$FRONTEND/master-data/page.tsx" << 'TSXEOF'
'use client';

import { useEffect, useState } from 'react';
import axios from 'axios';

export default function MasterDataPage() {
  const [items, setItems] = useState<any[]>([]);
  const [customers, setCustomers] = useState<any[]>([]);
  const [suppliers, setSuppliers] = useState<any[]>([]);

  useEffect(() => {
    axios.get('/api/master-data/items').then(r => setItems(r.data)).catch(() => {});
    axios.get('/api/master-data/customers').then(r => setCustomers(r.data)).catch(() => {});
    axios.get('/api/master-data/suppliers').then(r => setSuppliers(r.data)).catch(() => {});
  }, []);

  return (
    <main className="p-8 max-w-4xl mx-auto">
      <h1 className="text-3xl font-bold mb-6">Master Data</h1>

      <section className="mb-8">
        <h2 className="text-xl font-semibold mb-3">Items ({items.length})</h2>
        {items.length === 0 && <p className="text-neutral-500">No items yet.</p>}
        {items.map((item: any) => (
          <div key={item.id} className="border rounded p-3 mb-2">
            <span className="font-mono text-sm">{item.code}</span> — {item.name} ({item.type})
          </div>
        ))}
      </section>

      <section className="mb-8">
        <h2 className="text-xl font-semibold mb-3">Customers ({customers.length})</h2>
        {customers.length === 0 && <p className="text-neutral-500">No customers yet.</p>}
        {customers.map((c: any) => (
          <div key={c.id} className="border rounded p-3 mb-2">
            <span className="font-mono text-sm">{c.code}</span> — {c.name}
          </div>
        ))}
      </section>

      <section>
        <h2 className="text-xl font-semibold mb-3">Suppliers ({suppliers.length})</h2>
        {suppliers.length === 0 && <p className="text-neutral-500">No suppliers yet.</p>}
        {suppliers.map((s: any) => (
          <div key={s.id} className="border rounded p-3 mb-2">
            <span className="font-mono text-sm">{s.code}</span> — {s.name}
          </div>
        ))}
      </section>
    </main>
  );
}
TSXEOF

# ============================================================
# 9. Ontology AI Rules
# ============================================================
echo "Creating ontology AI rules..."

cat > ".agent/rules/ontology.md" << 'MDEOF'
# Ontology Data Platform Rules

This project uses the Ontology Data Platform architecture (Palantir-inspired).

## Layer Structure

| Layer | Module Path | Purpose |
|-------|------------|---------|
| Ontology Core | `modules/ontology/` | Object Type, Link Type, Field Definition management |
| Master Data | `modules/master-data/` | Items, Customers, Suppliers (concrete instances) |
| Transactions | `modules/transactions/` | Sales Orders, Purchase Orders (add as needed) |
| Functions | `modules/functions/` | Business logic registry (add as needed) |
| Actions | `modules/actions/` | Workflow triggers (add as needed) |
| Integrations | `modules/integrations/` | External system connectors (add as needed) |

## Rules

1. **Object Types define schema** — Master Data and Transactions conform to Object Type definitions
2. **Cross-module references are allowed** — e.g., Item → Supplier via foreign key in Prisma
3. **Each layer builds on lower layers** — Transactions reference Master Data, Functions operate on Master Data
4. **New master data entities** follow the Item/Customer/Supplier pattern (controller + service + dto + prisma model)
5. **All APIs must have OpenAPI decorators** — same rules as base template
MDEOF

# ============================================================
# 10. Generate Prisma & Verify Build
# ============================================================
echo ""
echo "Generating Prisma client..."
cd backend/app && npx prisma generate

echo ""
echo "Verifying backend build..."
npm run build

echo ""
echo "=== Ontology Platform initialized! ==="
echo ""
echo "New endpoints:"
echo "  GET/POST   /ontology/object-types"
echo "  GET/POST   /master-data/items"
echo "  GET/POST   /master-data/customers"
echo "  GET/POST   /master-data/suppliers"
echo ""
echo "Swagger UI:  http://localhost:3000/api/docs"
echo "Frontend:    /ontology, /master-data"
