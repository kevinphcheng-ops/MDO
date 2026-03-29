#!/bin/bash
set -e

echo "=== LIMO CI/CD Setup ==="
echo ""

# Check gh CLI
if ! command -v gh &> /dev/null; then
  echo "ERROR: GitHub CLI (gh) not found. Install: https://cli.github.com"
  exit 1
fi

# Check auth
if ! gh auth status &> /dev/null 2>&1; then
  echo "ERROR: Not logged in. Run: gh auth login"
  exit 1
fi

echo "GitHub CLI authenticated."
echo ""

# ---- Choose deploy platform ----
echo "Choose deploy platform:"
echo "  1) Railway"
echo "  2) Zeabur"
echo "  3) Skip (set up later)"
read -p "Enter choice [1-3]: " PLATFORM_CHOICE

case $PLATFORM_CHOICE in
  1)
    PLATFORM="railway"
    echo ""
    echo "Setting DEPLOY_PLATFORM=railway"
    gh variable set DEPLOY_PLATFORM --body "railway"

    echo ""
    echo "Enter your Railway API Token (from Railway Dashboard → Account → Tokens):"
    read -s RAILWAY_TOKEN
    gh secret set RAILWAY_TOKEN --body "$RAILWAY_TOKEN"
    echo "RAILWAY_TOKEN set."
    ;;
  2)
    PLATFORM="zeabur"
    echo ""
    echo "Setting DEPLOY_PLATFORM=zeabur"
    gh variable set DEPLOY_PLATFORM --body "zeabur"

    echo ""
    echo "Enter your Zeabur API Token (from Zeabur Dashboard → Settings → API Keys):"
    read -s ZEABUR_TOKEN
    gh secret set ZEABUR_TOKEN --body "$ZEABUR_TOKEN"
    echo "ZEABUR_TOKEN set."
    ;;
  3)
    echo "Skipping platform setup. Set later with:"
    echo "  gh variable set DEPLOY_PLATFORM --body 'railway'"
    echo "  gh secret set RAILWAY_TOKEN"
    ;;
esac

# ---- Create prod branch ----
echo ""
REPO=$(gh repo view --json nameWithOwner -q .nameWithOwner 2>/dev/null)
if [ -n "$REPO" ]; then
  if ! git show-ref --verify --quiet refs/heads/prod 2>/dev/null; then
    echo "Creating prod branch..."
    git branch prod
    git push -u origin prod
    echo "prod branch created."
  else
    echo "prod branch already exists."
  fi
  echo ""
  echo "NOTE: Branch protection requires GitHub Pro (paid) for private repos."
  echo "  prod branch is enforced via AI Rules (AGENTS.md) — AI IDEs will"
  echo "  not push directly to prod. To add GitHub-level protection later,"
  echo "  upgrade to Pro or make the repo public."
else
  echo "WARNING: Not in a GitHub repo. Skipping prod branch creation."
fi

# ---- GitHub notification settings ----
echo ""
echo "GitHub will automatically email the committer when CI fails."
echo "Make sure the CIO has email notifications enabled in GitHub Settings."

echo ""
echo "=== Setup complete ==="
echo ""
echo "Summary:"
echo "  - Deploy platform: ${PLATFORM:-not set}"
echo "  - CI: Runs on every push (backend + frontend build)"
echo "  - Deploy: Auto-deploy on push to main (dev) and prod (production)"
echo "  - prod branch: Protected (no direct push)"
echo ""
echo "Next steps:"
echo "  1. Push to main to trigger first CI run"
echo "  2. Verify CI passes in GitHub Actions tab"

# ============================================================
# === FUTURE: Enable PR Flow (uncomment and run when ready) ===
# ============================================================
#
# echo "Enabling PR flow on main branch..."
# gh api "repos/$REPO/branches/main/protection" \
#   --method PUT \
#   --input - <<'JSON'
# {
#   "required_status_checks": {
#     "strict": true,
#     "contexts": ["Backend Build", "Frontend Build"]
#   },
#   "enforce_admins": false,
#   "required_pull_request_reviews": {
#     "required_approving_review_count": 1
#   },
#   "restrictions": null
# }
# JSON
# echo "main branch now requires PR + review + CI pass."
# echo "CIO should create feature/* branches and submit PRs to main."
