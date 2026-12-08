#!/bin/sh

# Install local instructions, or fetch them with gh when unavailable.
# Overwrite existing instructions only after the source is copied successfully.

set -eu

if [ -z "${HOME:-}" ]; then
  echo "HOME must be set to install Copilot instructions." >&2
  exit 1
fi

script_dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
local_file="$script_dir/../personal-instructions/copilot-instructions.md"
destination_dir="$HOME/.copilot"

if [ ! -f "$local_file" ] && [ -f "$script_dir/copilot-instructions.md" ]; then
  local_file="$script_dir/copilot-instructions.md"
fi

if [ ! -f "$local_file" ] && ! command -v gh >/dev/null 2>&1; then
  echo "GitHub CLI (gh) is required when the local instructions file is unavailable." >&2
  exit 1
fi

mkdir -p "$destination_dir"
temp_file=$(mktemp "$destination_dir/.copilot-instructions.XXXXXX")
trap 'rm -f "$temp_file"' 0
trap 'exit 1' HUP INT TERM

if [ -f "$local_file" ]; then
  cp "$local_file" "$temp_file"
else
  gh api --hostname github.com \
    -H "Accept: application/vnd.github.raw+json" \
    repos/suzu-devworks/examples-github-copilot/contents/personal-instructions/copilot-instructions.md \
    > "$temp_file"
fi

mv -f "$temp_file" "$destination_dir/copilot-instructions.md"
echo "Installed $destination_dir/copilot-instructions.md"
