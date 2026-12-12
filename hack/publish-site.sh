#!/usr/bin/env bash
# Publish web/index.html to GitHub Pages as its own single-file page.
#
# Why not a branch deploy: GitHub Pages serves a repository, and this repo is a
# Go/Gno project. Pushing a `gh-pages` branch by hand is the fewest moving parts
# and needs nothing but git.
#
# Usage:
#   ./hack/publish-site.sh [remote-url]
#
# Default remote is the project repo. The script builds the page in a temp
# directory, commits it to a gh-pages branch and pushes that branch only.
set -euo pipefail

REMOTE="${1:-https://github.com/rammy-creator/house-gnome.git}"
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SRC="$ROOT/web"

[ -f "$SRC/index.html" ] || { echo "web/index.html missing"; exit 1; }

echo "→ checking the page for references it cannot serve"
if grep -Eq '<(link|script|img)[^>]+(src|href)="https?://' "$SRC/index.html"; then
  echo "  refusing to publish: the page loads an external asset."
  echo "  The in-app preview blocks external assets, so link them locally instead."
  exit 1
fi
echo "  ok: no external assets"

WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT
cd "$WORK"
git init -q
git checkout -q -b gh-pages
cp "$SRC/index.html" .
[ -f "$SRC/og-card.png" ] && cp "$SRC/og-card.png" .
printf 'house-gnome\n' > .nojekyll

git add -A
git -c user.email=deploy@local -c user.name=deploy commit -qm "site: House Gnome web client"
git remote add origin "$REMOTE"
git push -f origin gh-pages

echo
echo "Pushed. Then, once only:"
echo "  GitHub → repo Settings → Pages"
echo "  Source: Deploy from a branch"
echo "  Branch: gh-pages   Folder: / (root)"
echo
echo "URL will be:"
echo "  https://\$(echo "$REMOTE" | sed -E 's#.*github.com/([^/]+)/([^/.]+).*#\1.github.io/\2#')"
