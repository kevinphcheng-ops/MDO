# Docker Build Rules

Docker build MUST succeed after every code change. This is the deployment gate.

## Multi-Stage Build Pattern

All Dockerfiles use 3 stages: `deps` → `builder` → `runner`

```
Stage 1 (deps):    Install node_modules
Stage 2 (builder): Build application
Stage 3 (runner):  Minimal runtime image
```

## MANDATORY Rules

### .dockerignore
Every docker/ directory MUST have a `.dockerignore` that excludes `node_modules`. Without this, local macOS binaries get copied into the Linux container and break everything.

### Alpine + OpenSSL
Runner stage MUST install openssl for Prisma:
```dockerfile
RUN apk add --no-cache openssl
```

### Prisma Binary Targets
`schema.prisma` MUST include the ARM64 Alpine target:
```prisma
binaryTargets = ["native", "linux-musl-arm64-openssl-3.0.x"]
```

### Non-Root User
Runner stage MUST run as non-root:
```dockerfile
RUN addgroup --system --gid 1001 nodejs && \
    adduser --system --uid 1001 appuser && \
    chown -R appuser:nodejs /app
USER appuser
```

### Frontend: standalone
Next.js Dockerfile copies the standalone build output, NOT the full `.next` directory:
```dockerfile
COPY --from=builder /app/.next/standalone ./
COPY --from=builder /app/.next/static ./.next/static
COPY --from=builder /app/public ./public
```

### Backend: WORKDIR
Backend Dockerfile uses `WORKDIR /backend` (matches local folder name).

## Build Context

Docker build is run from the **project root**, not from the service directory:
```bash
# Correct — build context is project root
docker build -f backend/docker/Dockerfile .
docker build -f frontend/docker/Dockerfile .

# WRONG — build context is too narrow
# docker build -f Dockerfile backend/app/
```

This allows copying `shared/` types into the build.

## Verification

After any code change:
```bash
docker build -f backend/docker/Dockerfile .
docker build -f frontend/docker/Dockerfile .
```

Both must complete without errors.
