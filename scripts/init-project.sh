#!/bin/bash
set -e

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT_DIR"

echo "=== LIMO Project Init ==="
echo ""

# ---- Check prerequisites ----
if ! command -v node &> /dev/null; then
  echo "ERROR: Node.js not found. Install: https://nodejs.org"
  exit 1
fi

NODE_VERSION=$(node -v | cut -d'v' -f2 | cut -d'.' -f1)
if [ "$NODE_VERSION" -lt 20 ]; then
  echo "ERROR: Node.js 20+ required. Current: $(node -v)"
  exit 1
fi

echo "Node.js $(node -v) ✓"

# ---- Choose frontend stack ----
echo ""
echo "Choose frontend stack:"
echo "  1) Next.js — SSR/SSG, App Router, standalone Docker build"
echo "  2) Vite SPA — Client-side only, static files, nginx Docker build"
read -p "Enter choice [1-2]: " FE_CHOICE

case $FE_CHOICE in
  2)
    FE_STACK="vite"
    echo ""
    echo "Frontend: Vite SPA (React + @tanstack/react-router)"
    ;;
  *)
    FE_STACK="nextjs"
    echo ""
    echo "Frontend: Next.js (App Router + standalone output)"
    ;;
esac

# ---- Setup frontend from template ----
echo ""
echo "Setting up frontend ($FE_STACK)..."

# Clear frontend/app (keep directory)
rm -rf frontend/app/*
rm -rf frontend/app/.* 2>/dev/null || true

# Copy chosen template
cp -r "frontend/templates/$FE_STACK/." frontend/app/

# Copy corresponding Dockerfile
cp "frontend/docker/Dockerfile.$FE_STACK" frontend/docker/Dockerfile

# Save stack choice for AI IDEs to detect
echo "$FE_STACK" > frontend/app/.frontend-stack

echo "Frontend template ($FE_STACK) ✓"

# ---- Install dependencies ----
echo ""
echo "Installing backend dependencies..."
cd "$ROOT_DIR/backend/app" && npm install
echo "Backend ✓"

echo ""
echo "Installing frontend dependencies..."
cd "$ROOT_DIR/frontend/app" && npm install
echo "Frontend ✓"

cd "$ROOT_DIR"

# ---- Install AI Skills ----
echo ""
echo "Installing Vercel React Best Practices skill..."
npx skills add https://github.com/vercel-labs/agent-skills --skill vercel-react-best-practices --yes
echo "Vercel skill ✓"

# ---- Setup .env ----
if [ ! -f .env ]; then
  cp .env.example .env
  echo ""
  echo ".env created from .env.example"
  echo "Edit .env to set DATABASE_URL and other variables."
else
  echo ""
  echo ".env already exists, skipping."
fi

# ---- Verify builds ----
echo ""
echo "Verifying backend build..."
cd "$ROOT_DIR/backend/app" && npm run build
echo "Backend build ✓"

echo ""
echo "Verifying frontend build..."
cd "$ROOT_DIR/frontend/app" && npm run build
echo "Frontend build ✓"

cd "$ROOT_DIR"

# ---- Install git hooks ----
echo ""
echo "Installing git hooks (pre-push build check)..."
"$ROOT_DIR/scripts/install-hooks.sh"

# ---- CI/CD Setup ----
echo ""
if command -v gh &> /dev/null && gh auth status &> /dev/null 2>&1; then
  echo "GitHub CLI detected. Setting up CI/CD..."
  echo ""
  ./scripts/setup-ci.sh
else
  echo "GitHub CLI not found or not authenticated."
  echo "To set up CI/CD later, run: ./scripts/setup-ci.sh"
fi

echo ""
echo "=== Project initialized! ==="
echo ""
echo "Stack: Backend (NestJS) + Frontend ($FE_STACK)"
echo ""
echo "Quick start:"
echo "  Backend:  cd backend/app && npm run start:dev"
echo "  Frontend: cd frontend/app && npm run dev"
echo "  Both:     ./scripts/dev.sh"
echo ""
echo "  Swagger:  http://localhost:3000/api/docs"
echo "  Frontend: http://localhost:3001"
