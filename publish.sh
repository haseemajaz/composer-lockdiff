#!/usr/bin/env bash
# Publishes this repository to GitHub: repo, topics, issues and the v1.0.0 release.
# Needs `gh` logged in as vinay-tr. Run once, from a clean checkout of main.
set -euo pipefail
cd "$(dirname "$0")"

OWNER=vinay-tr
REPO="$OWNER/composer-lockdiff"
TAG=v1.0.0

fail() { echo "publish.sh: $*" >&2; exit 1; }

[ "$(gh api user --jq .login)" = "$OWNER" ] || fail "gh is not logged in as $OWNER"
[ "$(git branch --show-current)" = main ] || fail "not on main"
[ -z "$(git status --porcelain)" ] || fail "working tree is not clean"
[ "v$(node bin/composer-lockdiff.js --version)" = "$TAG" ] || fail "package.json version does not match $TAG"
npm test

gh repo create "$REPO" --public --source . --remote origin --push \
  --description "Compare two composer.lock files and flag supply-chain-relevant changes. Offline, zero dependencies."
gh repo edit "$REPO" --add-topic composer --add-topic php --add-topic supply-chain-security \
  --add-topic lockfile --add-topic cli
# SECURITY.md points at this form.
gh api --method PUT "repos/$REPO/private-vulnerability-reporting"

work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
awk -v dir="$work" '
  /^## / { n++; file = sprintf("%s/%02d", dir, n); print substr($0, 4) > (file ".title"); next }
  n      { print > (file ".md") }
' ISSUES.md
for title in "$work"/*.title; do
  gh issue create --repo "$REPO" --title "$(cat "$title")" --body-file "${title%.title}.md" \
    --label enhancement --label "good first issue"
done

gh release create "$TAG" --repo "$REPO" --target main --title "$TAG" --notes \
"First release. Compares two composer.lock files and flags new plugins, scripts, URL host and repository changes, abandoned packages, very high versions and license changes. Text and JSON output, exit codes for CI. See the README for usage and known limits."
echo "Done: https://github.com/$REPO"
