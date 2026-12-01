#!/usr/bin/env bash
# Deploy the static site to Cloudflare Pages via the API (direct upload).
#
# This is the manual deploy path. If the repo is connected to a Cloudflare
# Pages project with Git integration, you normally just `git push` and
# Cloudflare builds + deploys automatically — no need to run this.
#
# Usage:
#   ./deploy.sh            # build + upload to the quangng_com Pages project
#
# Requires CLOUDFLARE_API_TOKEN and CLOUDFLARE_ACCOUNT_ID in the environment.
set -euo pipefail
cd "$(dirname "$0")"

# Load .env (repo-local, else the Hermes profile) if the vars aren't set yet.
if [ -z "${CLOUDFLARE_API_TOKEN:-}" ] || [ -z "${CLOUDFLARE_ACCOUNT_ID:-}" ]; then
  for f in .env "$HOME/.hermes/profiles/bernt/.env"; do
    [ -f "$f" ] && set -a && . "$f" && set +a
  done
fi
: "${CLOUDFLARE_API_TOKEN:?CLOUDFLARE_API_TOKEN not set}"
: "${CLOUDFLARE_ACCOUNT_ID:?CLOUDFLARE_ACCOUNT_ID not set}"

PROJECT="quangng-com"
API="https://api.cloudflare.com/client/v4"
AUTH=(-H "Authorization: Bearer ${CLOUDFLARE_API_TOKEN}")

echo "==> hugo build"
hugo --gc --minify --destination public

echo "==> zipping public/ (contents at zip root)"
ZIP="$(mktemp -t quangng_deploy_XXXX).zip"
( cd public && rm -f "$ZIP" && zip -rq "$ZIP" . )

echo "==> ensure Pages project '${PROJECT}' exists"
curl -s -o /dev/null -X POST "${AUTH[@]}" \
  "${API}/accounts/${CLOUDFLARE_ACCOUNT_ID}/pages/projects" \
  -H "Content-Type: application/json" -d "{\"name\":\"${PROJECT}\"}" || true

echo "==> uploading deployment"
RESP="$(curl -s -X POST "${AUTH[@]}" \
  "${API}/accounts/${CLOUDFLARE_ACCOUNT_ID}/pages/projects/${PROJECT}/deployments" \
  -F "file=@${ZIP}")"
rm -f "$ZIP"

echo "$RESP" | python3 -c '
import sys, json
raw = sys.stdin.read()
try:
    d = json.loads(raw)
except Exception:
    print("unexpected response:", raw[:500]); sys.exit(1)
if d.get("success"):
    r = d.get("result") or {}
    print("deployed:", r.get("url"), "status:", r.get("status"))
else:
    print("ERROR:", json.dumps(d.get("errors")))
    sys.exit(1)
'
