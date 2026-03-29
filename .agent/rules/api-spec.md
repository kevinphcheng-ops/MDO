# API Specification: OpenAPI Required

Every API endpoint MUST be documented with OpenAPI/Swagger decorators from `@nestjs/swagger`.

## Required Decorators

### Controller Level

```typescript
@ApiTags('Product')          // Group name in Swagger UI
@Controller('products')
export class ProductController { ... }
```

### Method Level

```typescript
@Get()
@ApiOperation({ summary: 'List all products' })
@ApiResponse({ status: 200, description: 'Returns product list', type: [ProductDto] })
findAll() { ... }

@Post()
@ApiOperation({ summary: 'Create a product' })
@ApiResponse({ status: 201, description: 'Product created', type: ProductDto })
@ApiResponse({ status: 400, description: 'Validation error' })
create(@Body() dto: CreateProductDto) { ... }

@Get(':id')
@ApiOperation({ summary: 'Get product by ID' })
@ApiResponse({ status: 200, description: 'Product found', type: ProductDto })
@ApiResponse({ status: 404, description: 'Product not found' })
findOne(@Param('id') id: string) { ... }
```

### DTO Level

```typescript
export class CreateProductDto {
  @ApiProperty({ description: 'Product name', example: 'Widget A' })
  @IsString()
  @IsNotEmpty()
  name: string;

  @ApiProperty({ description: 'Product description', required: false })
  @IsOptional()
  @IsString()
  description?: string;

  @ApiProperty({ description: 'Unit price', example: 29.99 })
  @IsNumber()
  @Min(0)
  price: number;
}
```

## Swagger UI

Available at: `http://localhost:3000/api/docs`

Already configured in `backend/app/src/main.ts`. No additional setup needed.

## Validation

Use `class-validator` decorators on DTOs. The global `ValidationPipe` is already enabled in `main.ts` with:
- `whitelist: true` — strips unknown properties
- `forbidNonWhitelisted: true` — rejects unknown properties
- `transform: true` — auto-transforms types
