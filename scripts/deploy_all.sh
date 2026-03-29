#!/bin/bash
set -e

echo "=== LIMO Deploy All ==="
echo "This script deploys backend and frontend."
echo ""

# Check environment
if [ -z "$NODE_ENV" ]; then
  echo "ERROR: NODE_ENV not set. Use: export NODE_ENV=production"
  exit 1
fi

echo "Environment: $NODE_ENV"
echo ""

# Backend
echo "--- Deploying Backend ---"
cd backend/app
npm ci
npm run build
echo "Backend build complete."

# Frontend
echo "--- Deploying Frontend ---"
cd ../../frontend/app
npm ci
npm run build
echo "Frontend build complete."

echo ""
echo "=== Build complete. Deploy to your platform (Railway / AWS). ==="
