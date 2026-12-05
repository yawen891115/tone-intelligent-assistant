#!/usr/bin/env bash
# Build the integrated T-One front end: upstream commit + upstream.patch + the chat view in ../chat-ui/src.
#   integration/apply.sh [target-dir]        default: ./tone-front
# Then, inside target-dir:  npx pnpm@8 install && NODE_OPTIONS=--openssl-legacy-provider npx pnpm@8 start
set -euo pipefail

BASE=65a8a78e5268f0368682d696e41c7132021c06c5   # see NOTICE.md
ROOT=$(cd "$(dirname "$0")/.." && pwd)
DEST=$(realpath -m "${1:-$ROOT/tone-front}")

mkdir -p "$DEST" && cd "$DEST"
git init -q
git remote add origin https://github.com/Huanli-Gong/tone-front.git
git fetch -q --depth 1 origin "$BASE"
git checkout -q FETCH_HEAD
git apply "$ROOT/integration/upstream.patch"

VIEW=src/components/HelperChatBoot/RagChat
mkdir -p "$VIEW"
cp "$ROOT"/chat-ui/src/* "$VIEW"/
echo "ready: $DEST"
