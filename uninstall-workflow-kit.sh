#!/usr/bin/env bash
# Remove solo-dev-ai-kit local files from a project.
#
# Uses .workflow-kit/manifest: a file is removed only when its current hash
# still matches the hash recorded at install time. Files you edited are kept.
# Never touches GitHub issues, the Project board, labels, PRs, or app code.
#
# Usage:
#   ./uninstall-workflow-kit.sh --target /path/to/my-app
#   ./uninstall-workflow-kit.sh --target . --dry-run
#   ./uninstall-workflow-kit.sh --target . --keep-agents
set -euo pipefail

KIT_DIR="$(cd "$(dirname "$0")" && pwd)"
TARGET=""
DRY_RUN=false
KEEP_AGENTS=false

PROTECTED_PATHS=(
  docs/how-to-run.md
  docs/project-guidelines.md
)

usage() {
  cat <<'EOF'
Usage: ./uninstall-workflow-kit.sh --target /path/to/app [options]

  --target DIR     Project directory (default: cwd)
  --dry-run        Show what would be removed
  --keep-agents    Leave AGENTS.md in place
  -h, --help       Show this help
EOF
  exit "${1:-0}"
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --target) TARGET="$2"; shift 2 ;;
    --dry-run) DRY_RUN=true; shift ;;
    --keep-agents) KEEP_AGENTS=true; shift ;;
    -h|--help) usage 0 ;;
    *) echo "Unknown option: $1" >&2; usage 1 ;;
  esac
done

[[ -n "$TARGET" ]] || TARGET="$(pwd)"
TARGET="$(cd "$TARGET" && pwd)"
MANIFEST="$TARGET/.workflow-kit/manifest"

if [[ ! -f "$MANIFEST" ]]; then
  echo "No .workflow-kit/manifest in $TARGET." >&2
  echo "This project was installed by an older kit or by hand. Options:" >&2
  echo "  1. Re-run bootstrap.sh from this kit (writes a manifest), then uninstall again." >&2
  echo "  2. Remove the kit files manually and review with git diff." >&2
  exit 1
fi

hash_file() {
  if command -v sha256sum >/dev/null 2>&1; then
    sha256sum "$1" | cut -d' ' -f1
  else
    shasum -a 256 "$1" | cut -d' ' -f1
  fi
}

is_protected() {
  local rel="$1" p
  for p in "${PROTECTED_PATHS[@]}"; do [[ "$rel" == "$p" ]] && return 0; done
  return 1
}

removed=0
skipped=0

$DRY_RUN && echo "→ DRY RUN — nothing will be removed"
echo "→ Uninstall workflow kit from: $TARGET"
echo "→ GitHub board / issues / labels: NOT touched"
echo ""

while IFS=$'\t' read -r rel expected; do
  rel="${rel%$'\r'}"
  [[ -n "$rel" ]] || continue
  [[ "$rel" == \#* ]] && continue
  [[ "$rel" == path=* ]] && rel="${rel#path=}"

  if is_protected "$rel"; then
    echo "  kept (protected): $rel"
    continue
  fi
  if [[ "$rel" == "AGENTS.md" && "$KEEP_AGENTS" == true ]]; then
    echo "  kept (--keep-agents): AGENTS.md"
    continue
  fi

  abs="$TARGET/$rel"
  [[ -e "$abs" ]] || continue

  if [[ -n "${expected:-}" && -f "$abs" ]]; then
    current="$(hash_file "$abs")"
    if [[ "$current" != "$expected" ]]; then
      echo "  skip (modified): $rel"
      skipped=$((skipped + 1))
      continue
    fi
  fi

  if $DRY_RUN; then
    echo "  [dry-run] would remove: $rel"
  else
    rm -rf "$abs"
    echo "  removed: $rel"
  fi
  removed=$((removed + 1))
done <"$MANIFEST"

for dir in scripts .cursor/rules .cursor/commands .agents/rules .gemini .github/ISSUE_TEMPLATE docs/skills; do
  [[ -d "$TARGET/$dir" ]] || continue
  if [[ -z "$(ls -A "$TARGET/$dir" 2>/dev/null)" ]]; then
    $DRY_RUN || rmdir "$TARGET/$dir"
    echo "  removed empty dir: $dir/"
  fi
done

if $DRY_RUN; then
  echo ""
  echo "Dry run complete — re-run without --dry-run to uninstall."
else
  rm -rf "$TARGET/.workflow-kit"
  echo ""
  echo "Uninstalled ($removed removed, $skipped kept as modified)."
  echo "GitHub Project, issues, labels, and app code were not modified."
  echo "Review with: git diff --stat"
fi
