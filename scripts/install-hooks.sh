#!/bin/bash
# Install git hooks for build verification before push

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
HOOK_DIR="$ROOT_DIR/.git/hooks"

mkdir -p "$HOOK_DIR"

cat > "$HOOK_DIR/pre-push" << 'HOOKEOF'
#!/bin/bash
echo "=== Pre-push: verifying builds ==="

ROOT_DIR="$(git rev-parse --show-toplevel)"

echo "Building backend..."
cd "$ROOT_DIR/backend/app" && npm run build --silent 2>&1
if [ $? -ne 0 ]; then
  echo ""
  echo "ERROR: Backend build failed. Push aborted."
  echo "Fix build errors and try again."
  exit 1
fi
echo "Backend ✓"

echo "Building frontend..."
cd "$ROOT_DIR/frontend/app" && npm run build --silent 2>&1
if [ $? -ne 0 ]; then
  echo ""
  echo "ERROR: Frontend build failed. Push aborted."
  echo "Fix build errors and try again."
  exit 1
fi
echo "Frontend ✓"

echo "=== Builds passed. Pushing... ==="
HOOKEOF

chmod +x "$HOOK_DIR/pre-push"
echo "Git pre-push hook installed. Builds will be verified before every push."
