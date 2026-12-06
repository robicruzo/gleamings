#!/usr/bin/env bash
# tools/new_listing.sh <dir> <package_name> [deps...]
# Create a minimal Gleam project for a book listing (no git, no CI, no README).
set -euo pipefail
dir="$1"; name="$2"; shift 2
mkdir -p "$dir/src" "$dir/test"
cat > "$dir/gleam.toml" <<TOML
name = "$name"
version = "1.0.0"

[dependencies]
gleam_stdlib = ">= 1.0.0 and < 2.0.0"

[dev_dependencies]
gleeunit = ">= 1.0.0 and < 2.0.0"
TOML
printf '*.beam\n*.ez\n/build\nerl_crash.dump\n' > "$dir/.gitignore"
if [ "$#" -gt 0 ]; then (cd "$dir" && gleam add "$@" >/dev/null 2>&1); fi
