#!/bin/sh

if [ "$#" -eq 0 ]; then
  echo "Usage: $0 [--fix] <markdown-file-or-glob> [...]" >&2
  exit 2
fi

if [ -f pnpm-lock.yaml ] && command -v pnpm >/dev/null 2>&1; then
  if [ -x node_modules/.bin/markdownlint-cli2 ]; then
    exec pnpm exec markdownlint-cli2 --no-globs "$@"
  fi
  exec pnpm dlx markdownlint-cli2 --no-globs "$@"
fi

if command -v npx >/dev/null 2>&1; then
  exec npx -y markdownlint-cli2 --no-globs "$@"
fi

echo "Cannot run markdownlint-cli2: npx is not available." >&2
exit 1
