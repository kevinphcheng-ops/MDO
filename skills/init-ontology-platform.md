# Skill: Initialize Ontology Data Platform

Use this skill to upgrade the base project into a Palantir-inspired Ontology Data Platform (e.g., MDM, Digital Middle Platform).

## Quick Start (One Command)

```bash
./scripts/init-ontology.sh
```

This creates all Ontology modules, Prisma models, frontend pages, and AI rules automatically.

## Manual Setup (below)

This adds specialized modules for managing Object Types, Link Types, Functions, Actions, and Integrations.

## Overview

The Ontology Platform has these layers:

```
Layer 1: Ontology Core    — Object Type definitions, Link Types, Field Definitions
Layer 2: Master Data      — Concrete data instances (Items, Customers, Suppliers)
Layer 3: Functions         — Executable business logic (validation, calculation)
Layer 4: Actions           — Workflow triggers (approval, sync, scheduled jobs)
Layer 5: Transactions      — Transactional data (Orders, Invoices)
Layer 6: Integrations      — External system connectors (SAP, Oracle, APIs)
```

## Steps

### 1. Create Module Structure

```bash
mkdir -p backend/app/src/modules/{ontology,master-data,transactions,functions,actions,integrations}
```

### 2. Ontology Core Module

`backend/app/src/modules/ontology/` manages:
- **Object Types** — dynamic entity definitions (like Prisma models but configurable at runtime)
- **Link Types** — relationships between objects (one-to-many, many-to-many)
- **Field Definitions** — dynamic field schema per object type
- **Interfaces** — abstract definitions that object types implement

### 3. Master Data Modules

Create sub-modules under `backend/app/src/modules/master-data/`:
- `items/` — Product and material master records
- `customers/` — Customer information
- `suppliers/` — Supplier information

### 4. Transaction Modules

Create under `backend/app/src/modules/transactions/`:
- `sales-orders/`
- `purchase-orders/`
- `production-orders/`

### 5. Function & Action Modules

- `functions/` — Registerable business functions (validation, calculation, transformation)
- `actions/` — Workflow actions that compose functions with triggers and conditions

### 6. Integration Module

`backend/app/src/modules/integrations/` manages:
- External system connections (SAP, Oracle, WMS)
- Field mappings between internal and external schemas
- Sync job definitions and execution logs

### 7. Add Ontology Rule

Create `.agent/rules/ontology.md` with rules specific to the Ontology Platform architecture.

### 8. Update Frontend

Create dashboard views mirroring each layer:
```
frontend/app/src/app/
├── ontology/          # Object Type, Link Type, Field management
├── master-data/       # Item, Customer, Supplier CRUD
├── transactions/      # Order management
├── functions/         # Function registry
├── actions/           # Action registry
└── integrations/      # Integration management
```

## Key Design Principles

- Object Types are metadata — they define the schema for master data and transactions
- Master Data instances conform to Object Type definitions
- Functions are stateless, reusable business logic
- Actions compose Functions with triggers and workflow rules
- Integrations map internal Object Types to external system schemas
