# Lambda Functions

AWS Lambda functions for event-driven workloads: adapters, consumers, scheduled jobs.

Each Lambda is a self-contained folder:
```
lambdas/
├── adapter-xxx/
│   ├── index.ts
│   └── package.json
└── consumer-xxx/
    ├── index.ts
    └── package.json
```

**When to use Lambda vs ECS:**
- **Lambda**: Short-lived tasks, event triggers, scheduled jobs, < 15 min runtime
- **ECS**: Long-running API servers, the main backend/frontend
