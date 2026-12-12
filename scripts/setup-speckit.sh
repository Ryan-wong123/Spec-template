#!/usr/bin/env bash
# One-shot Spec Kit setup: core skills + the bundled bug extension together.
# Run from the repository root (new empty repo or existing project).
#
# Usage: scripts/setup-speckit.sh [--integrations claude,codex] [--script sh|ps|py] [--no-init]
#   --integrations  comma-separated list; first one is used for `specify init` (default: claude,codex)
#   --script        Spec Kit script type (default: sh)
#   --no-init       skip `specify init` (repo already initialized); still installs integrations + bug
set -euo pipefail

INTEGRATIONS="claude,codex"
SCRIPT_TYPE="sh"
DO_INIT=1

while [ $# -gt 0 ]; do
  case "$1" in
    --integrations) INTEGRATIONS="$2"; shift 2 ;;
    --script) SCRIPT_TYPE="$2"; shift 2 ;;
    --no-init) DO_INIT=0; shift ;;
    -h|--help) sed -n '2,9p' "$0"; exit 0 ;;
    *) echo "Unknown option: $1" >&2; exit 2 ;;
  esac
done

command -v specify >/dev/null 2>&1 || {
  echo "specify not found. Install it first: uv tool install specify-cli" >&2; exit 1; }

IFS=',' read -r -a INTS <<< "$INTEGRATIONS"

if [ "$DO_INIT" -eq 1 ]; then
  # Install the bug extension during init, together with the core skills.
  EXT_ARGS=()
  if specify init --help 2>&1 | grep -q -- "--extension"; then
    EXT_ARGS=(--extension bug)
  fi
  echo "==> specify init --here --integration ${INTS[0]} --script $SCRIPT_TYPE ${EXT_ARGS[*]:-}"
  specify init --here --integration "${INTS[0]}" --script "$SCRIPT_TYPE" ${EXT_ARGS[@]+"${EXT_ARGS[@]}"}
fi

# Install remaining integrations BEFORE the bug extension so its skills are
# registered for every integration.
for i in "${INTS[@]}"; do
  if [ "$DO_INIT" -eq 1 ] && [ "$i" = "${INTS[0]}" ]; then continue; fi
  echo "==> specify integration install $i"
  specify integration install "$i" || echo "WARN: integration install '$i' failed or already present" >&2
done

if specify extension list 2>/dev/null | grep -qiw "bug"; then
  echo "==> bug extension already installed"
else
  echo "==> specify extension add bug"
  specify extension add bug
fi

# Verify the three bug skills exist for each requested integration.
missing=0
for i in "${INTS[@]}"; do
  case "$i" in
    claude) dir=".claude/skills" ;;
    codex)  dir=".agents/skills" ;;
    *) echo "NOTE: no skill-path check for integration '$i'"; continue ;;
  esac
  for s in assess fix test; do
    if [ ! -e "$dir/speckit-bug-$s" ]; then
      echo "MISSING: $dir/speckit-bug-$s ($i)" >&2; missing=1
    fi
  done
done

if [ "$missing" -eq 1 ]; then
  echo "Some bug skills were not registered. Check 'specify extension list' and 'specify extension --help'" >&2
  echo "for this version's re-registration step; do not reinstall blindly." >&2
  exit 1
fi
echo "Done. Restart your agent sessions to load the 12 skills (9 core + 3 bug)."
