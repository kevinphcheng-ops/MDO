# ---- Stage 1: Dependencies ----
FROM node:22-alpine AS deps
WORKDIR /backend
COPY backend/app/package*.json ./
RUN npm ci

# ---- Stage 2: Builder ----
FROM node:22-alpine AS builder
WORKDIR /backend
COPY --from=deps /backend/node_modules ./node_modules
COPY backend/app/ ./
COPY shared/ ../shared/
RUN npx prisma generate
RUN npm run build

# ---- Stage 3: Runner ----
FROM node:22-alpine AS runner
RUN apk add --no-cache openssl
WORKDIR /backend

ENV NODE_ENV=production

# Copy only what's needed for runtime
COPY --from=builder /backend/dist ./dist
COPY --from=builder /backend/node_modules ./node_modules
COPY --from=builder /backend/package.json ./
COPY --from=builder /backend/prisma ./prisma

# Non-root user
RUN addgroup --system --gid 1001 nodejs && \
    adduser --system --uid 1001 nestjs && \
    chown -R nestjs:nodejs /backend
USER nestjs

EXPOSE 3000
CMD ["node", "dist/main"]
