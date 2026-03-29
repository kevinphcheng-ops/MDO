#!/bin/bash
# Start both frontend and backend in development mode

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"

# Detect frontend stack
FE_STACK="nextjs"
if [ -f "$ROOT_DIR/frontend/app/.frontend-stack" ]; then
  FE_STACK=$(cat "$ROOT_DIR/frontend/app/.frontend-stack")
fi

echo "Starting backend..."
(cd "$ROOT_DIR/backend/app" && npm run start:dev) &
BACKEND_PID=$!

echo "Starting frontend ($FE_STACK)..."
if [ "$FE_STACK" = "vite" ]; then
  # Vite: port is set in vite.config.ts (3001)
  (cd "$ROOT_DIR/frontend/app" && npm run dev) &
else
  # Next.js: use --port flag
  (cd "$ROOT_DIR/frontend/app" && npm run dev -- --port 3001) &
fi
FRONTEND_PID=$!

echo ""
echo "Backend:  http://localhost:3000"
echo "Swagger:  http://localhost:3000/api/docs"
echo "Frontend: http://localhost:3001"
echo ""
echo "Press Ctrl+C to stop both services"

trap "kill $BACKEND_PID $FRONTEND_PID 2>/dev/null" EXIT
wait
