#!/usr/bin/env bash
# scripts/verify.sh — the one gate. CI, the pre-PR hook and the Stop hook all run this,
# so they can't drift apart. Needs node_modules (npm ci). No API key: the build doesn't call Anthropic.
set -euo pipefail
cd "$(dirname "$0")/.."
step() { printf '\n== %s\n' "$1"; }

step "Lint";      npm run lint
step "Typecheck"; npx tsc --noEmit
step "Build";     NEXT_TELEMETRY_DISABLED=1 npm run build
printf '\nverify: all checks passed\n'
