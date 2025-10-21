#!/usr/bin/env bash
# Purpose: Install Bash functions/aliases to run codebase_condenser.py from anywhere on Linux.
# Effect: Updates ~/.bashrc with a managed block that defines:
#   condense, condensecode, cpreview, cdefaults
# Idempotent: Yes (replaces the same managed block if present)

set -euo pipefail

# Resolve repo root (this file is setup/linux/condensecode.sh)
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"
PYTHON_BIN="${PYTHON:-python3}"
TARGET_SCRIPT="$REPO_ROOT/src/codebase_condenser.py"

if ! command -v "$PYTHON_BIN" >/dev/null 2>&1; then
  echo "Error: python3 not found on PATH"
  exit 1
fi

if [ ! -f "$TARGET_SCRIPT" ]; then
  echo "Error: $TARGET_SCRIPT not found"
  exit 1
fi

PROFILE="${HOME}/.bashrc"
MARK_BEGIN="# >>> codebase_condenser (managed) >>>"
MARK_END="# <<< codebase_condenser (managed) <<<"

mkdir -p "$(dirname "$PROFILE")"
touch "$PROFILE"

STAMP="$(date +%Y%m%d-%H%M%S)"
cp "$PROFILE" "$PROFILE.bak.$STAMP"

# Build managed block (single-quoted EOF to avoid expansion here)
NEW_BLOCK=$(cat <<'EOF'
# >>> codebase_condenser (managed) >>>
# Functions to run the repo-local codebase_condenser.py

__CBC_REPO_ROOT__="__REPO_ROOT__"
__CBC_SCRIPT__="$__CBC_REPO_ROOT__/src/codebase_condenser.py"
__CBC_PY__="${PYTHON:-python3}"

condense() {
  local dir="${1:-.}"; shift || true
  "$__CBC_PY__" "$__CBC_SCRIPT__" "$dir" "$@"
}
alias condensecode=condense

cpreview() {
  local dir="${1:-.}"; shift || true
  "$__CBC_PY__" "$__CBC_SCRIPT__" "$dir" --preview "$@"
}

cdefaults() {
  "$__CBC_PY__" "$__CBC_SCRIPT__" --show-defaults
}
# <<< codebase_condenser (managed) <<<
EOF
)

# Inject resolved path
NEW_BLOCK="${NEW_BLOCK/__REPO_ROOT__/$REPO_ROOT}"

# Replace existing block or append
if grep -Fq "$MARK_BEGIN" "$PROFILE"; then
  awk -v begin="$MARK_BEGIN" -v end="$MARK_END" -v repl="$NEW_BLOCK" '
    BEGIN{printed=0}
    {
      if(index($0, begin)){inblk=1; if(!printed){print repl; printed=1} next}
      if(index($0, end)){inblk=0; next}
      if(!inblk) print
    }
    END{if(!printed) print repl}
  ' "$PROFILE" > "$PROFILE.tmp.$$" && mv "$PROFILE.tmp.$$" "$PROFILE"
else
  printf "\n%s\n" "$NEW_BLOCK" >> "$PROFILE"
fi

echo "Installed Bash functions to: $PROFILE"
echo "Backup saved to: $PROFILE.bak.$STAMP"
echo "Reload your shell with:  source \"$PROFILE\""
