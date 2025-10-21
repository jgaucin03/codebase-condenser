#!/usr/bin/env bash
# Installs zsh functions/aliases for codebase_condenser.py on macOS by updating ~/.zshrc

set -euo pipefail

# Resolve repo root (this file is setup/macos/condensecode.sh)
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

ZDOTDIR_RESOLVED="${ZDOTDIR:-$HOME}"
PROFILE="$ZDOTDIR_RESOLVED/.zshrc"
MARK_BEGIN="# >>> codebase_condenser (managed) >>>"
MARK_END="# <<< codebase_condenser (managed) <<<"

mkdir -p "$(dirname "$PROFILE")"
touch "$PROFILE"

# Create timestamped backup once per run
STAMP="$(date +%Y%m%d-%H%M%S)"
cp "$PROFILE" "$PROFILE.bak.$STAMP"

# Build managed block (use single-quoted EOF to avoid expansion here)
NEW_BLOCK=$(cat <<'EOF'
# >>> codebase_condenser (managed) >>>
# Functions and aliases to run the repo-local codebase_condenser.py

# Repo path and script path captured at install time:
__CBC_REPO_ROOT__="__REPO_ROOT__"
__CBC_SCRIPT__="$__CBC_REPO_ROOT__/src/codebase_condenser.py"
__CBC_PY__="${PYTHON:-python3}"

# Main command: condense / condensecode
condense() {
  local dir="${1:-.}"; shift || true
  "$__CBC_PY__" "$__CBC_SCRIPT__" "$dir" "$@"
}
alias condensecode=condense

# Preview helper: cpreview [dir] [extra args]
cpreview() {
  local dir="${1:-.}"
  shift || true
  "$__CBC_PY__" "$__CBC_SCRIPT__" "$dir" --preview "$@"
}

# Show defaults
cdefaults() {
  "$__CBC_PY__" "$__CBC_SCRIPT__" --show-defaults
}
# <<< codebase_condenser (managed) <<<
EOF
)

# Inject resolved paths
NEW_BLOCK="${NEW_BLOCK/__REPO_ROOT__/$REPO_ROOT}"

# Replace existing managed block or append
if grep -Fq "$MARK_BEGIN" "$PROFILE"; then
  # Replace between markers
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
  {
    printf "\n%s\n" "$NEW_BLOCK"
  } >> "$PROFILE"
fi

echo "Installed shell functions to: $PROFILE"
echo "A backup was saved to: $PROFILE.bak.$STAMP"
echo "Reload your shell with:  source \"$PROFILE\""
