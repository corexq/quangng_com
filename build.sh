#!/usr/bin/env bash
# Build the static site with Hugo.
#   ./build.sh            -> builds to public/
#   ./build.sh --deploy   -> builds, then rsyncs public/ to the server
#   ./build.sh --serve    -> builds and runs the Hugo live server (localhost:1313)
set -euo pipefail
cd "$(dirname "$0")"

DEPLOY=0
SERVE=0
for a in "$@"; do
  case "$a" in
    --deploy) DEPLOY=1 ;;
    --serve)  SERVE=1 ;;
  esac
done

echo "==> hugo build"
hugo --gc --minify --destination public

if [ "$SERVE" = 1 ]; then
  echo "==> serving at http://localhost:1313"
  exec hugo server --disableFastRender --destination public
fi

if [ "$DEPLOY" = 1 ]; then
  DEST="${DEPLOY_DEST:-}"
  if [ -z "$DEST" ]; then
    echo "Set DEPLOY_DEST=user@host:/path (or edit this script) to enable --deploy"
    exit 1
  fi
  echo "==> rsync public/ -> $DEST"
  rsync -avz --delete public/ "$DEST"
  echo "deployed."
fi
