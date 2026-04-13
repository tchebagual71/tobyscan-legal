#!/usr/bin/env bash
# ─────────────────────────────────────────────────────────────────────────────
# TobyScan Legal Site — GitHub Pages Setup
# Run once from ~/tobyscan-legal/: ./setup-github-pages.sh
#
# After running this, your URLs will be:
#   Privacy policy:  https://tchebagual71.github.io/tobyscan-legal/privacy.html
#   Support page:    https://tchebagual71.github.io/tobyscan-legal/
# ─────────────────────────────────────────────────────────────────────────────
set -euo pipefail

GITHUB_USER="tchebagual71"
REPO_NAME="tobyscan-legal"

echo "──────────────────────────────────────"
echo "  TobyScan Legal Site → GitHub Pages"
echo "──────────────────────────────────────"
echo ""

# Check gh CLI is available
if ! command -v gh &> /dev/null; then
  echo "❌  GitHub CLI (gh) not found."
  echo "   Install it: brew install gh"
  echo "   Then authenticate: gh auth login"
  exit 1
fi

# Check git is configured
if ! git config user.email &> /dev/null; then
  echo "❌  Git user not configured."
  echo "   git config --global user.email 'tobyn.dieckman@gmail.com'"
  echo "   git config --global user.name 'Tobyn Dieckman'"
  exit 1
fi

# Init repo if not already
if [ ! -d ".git" ]; then
  echo "▶ Initialising git repo..."
  git init
  git add .
  git commit -m "Add TobyScan legal pages (privacy policy + support)"
fi

# Create GitHub repo and push
echo "▶ Creating public GitHub repo: $GITHUB_USER/$REPO_NAME..."
gh repo create "$REPO_NAME" --public --source=. --remote=origin --push 2>/dev/null || {
  echo "   Repo may already exist — pushing to existing..."
  git remote add origin "https://github.com/$GITHUB_USER/$REPO_NAME.git" 2>/dev/null || true
  git push -u origin main 2>/dev/null || git push -u origin master 2>/dev/null || true
}

# Enable GitHub Pages via API
echo ""
echo "▶ Enabling GitHub Pages (source: main branch, / root)..."
gh api \
  --method POST \
  -H "Accept: application/vnd.github+json" \
  "/repos/$GITHUB_USER/$REPO_NAME/pages" \
  -f source='{"branch":"main","path":"/"}' \
  2>/dev/null || \
gh api \
  --method POST \
  -H "Accept: application/vnd.github+json" \
  "/repos/$GITHUB_USER/$REPO_NAME/pages" \
  -f source='{"branch":"master","path":"/"}' \
  2>/dev/null || \
echo "   (Pages may already be enabled, or may need manual activation in repo Settings)"

echo ""
echo "──────────────────────────────────────"
echo "  Done!"
echo "──────────────────────────────────────"
echo ""
echo "GitHub Pages takes 1–2 minutes to go live."
echo ""
echo "Your URLs:"
echo "  Privacy:  https://$GITHUB_USER.github.io/$REPO_NAME/privacy.html"
echo "  Support:  https://$GITHUB_USER.github.io/$REPO_NAME/"
echo ""
echo "Use these in App Store Connect:"
echo "  Privacy Policy URL:  https://$GITHUB_USER.github.io/$REPO_NAME/privacy.html"
echo "  Support URL:         https://$GITHUB_USER.github.io/$REPO_NAME/"
echo ""
