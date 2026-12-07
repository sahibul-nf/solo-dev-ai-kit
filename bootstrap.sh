#!/usr/bin/env bash
# Install / update solo-dev-ai-kit — markdown rules for AI agents.
#
# Usage:
#   ./bootstrap.sh --target /path/to/my-app --repo owner/my-app --tools cursor,antigravity
#   ./bootstrap.sh --target . --dry-run
#
# No GitHub calls and no board scripts: GitHub Projects syncs the board natively.
set -euo pipefail

KIT_DIR="$(cd "$(dirname "$0")" && pwd)"
KIT_VERSION=14

TARGET=""
GH_REPO=""
TOOLS="cursor"
INTEGRATION_BRANCH=""
PRODUCTION_BRANCH=""
CI_TEST_COMMAND="run tests"
APP_STACK=""
MAIN_ONLY=false
FORCE=false
DRY_RUN=false
SINGLE_BRANCH=false

REPO_CLI=""
TOOLS_CLI=""
CI_TEST_CLI=""
APP_STACK_CLI=""
INTEGRATION_BRANCH_CLI=""
PRODUCTION_BRANCH_CLI=""
PRESERVE_BRANCHES=false
IS_UPDATE=false

usage() {
  cat <<'EOF'
Usage: ./bootstrap.sh --target /path/to/app [options]

  --target DIR                 Project directory (default: cwd)
  --repo owner/name            GitHub repo (default: detect from git remote)
  --tools LIST                 cursor,antigravity,codex,claude,gemini (default: cursor)
  --ci-test "CMD"              Test command used in docs (default: "run tests")
  --app-stack web|mobile|both  Default: auto (pubspec.yaml → mobile, else web)
  --integration-branch NAME    Default: dev/develop if present, else production
  --production-branch NAME     Default: main or master
  --main-only                  Single-branch repo
  --force                      Overwrite docs/how-to-run.md
  --dry-run                    Show what would change, write nothing
  -h, --help                   Show this help
EOF
  exit "${1:-0}"
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --target) TARGET="$2"; shift 2 ;;
    --repo) GH_REPO="$2"; REPO_CLI="$2"; shift 2 ;;
    --tools) TOOLS="$2"; TOOLS_CLI="$2"; shift 2 ;;
    --ci-test) CI_TEST_COMMAND="$2"; CI_TEST_CLI="$2"; shift 2 ;;
    --app-stack) APP_STACK="$2"; APP_STACK_CLI="$2"; shift 2 ;;
    --integration-branch) INTEGRATION_BRANCH="$2"; INTEGRATION_BRANCH_CLI="$2"; shift 2 ;;
    --production-branch) PRODUCTION_BRANCH="$2"; PRODUCTION_BRANCH_CLI="$2"; shift 2 ;;
    --main-only) MAIN_ONLY=true; shift ;;
    --force) FORCE=true; shift ;;
    --dry-run) DRY_RUN=true; shift ;;
    -h|--help) usage 0 ;;
    *) echo "Unknown option: $1" >&2; usage 1 ;;
  esac
done

[[ -n "$TARGET" ]] || TARGET="$(pwd)"
TARGET="$(cd "$TARGET" && pwd)"

env_get() {
  local key="$1" file="$2" line
  [[ -f "$file" ]] || return 0
  line="$(grep -E "^${key}=" "$file" 2>/dev/null | head -1 || true)"
  [[ -n "$line" ]] || return 0
  line="${line#*=}"
  line="${line%%#*}"
  line="${line%"${line##*[![:space:]]}"}"
  line="${line#"${line%%[![:space:]]*}"}"
  line="${line%\"}"
  line="${line#\"}"
  printf '%s' "$line"
}

# Reuse settings from an existing install unless overridden by a CLI flag.
ENV_FILE="$TARGET/.workflow-kit.env"
if [[ -f "$ENV_FILE" ]]; then
  IS_UPDATE=true
  if [[ -z "$REPO_CLI" ]]; then GH_REPO="$(env_get GH_REPO "$ENV_FILE")"; fi
  if [[ -z "$TOOLS_CLI" ]]; then TOOLS="$(env_get WORKFLOW_TOOLS "$ENV_FILE" || true)"; [[ -n "$TOOLS" ]] || TOOLS="cursor"; fi
  if [[ -z "$CI_TEST_CLI" ]]; then
    v="$(env_get CI_TEST_COMMAND "$ENV_FILE")"; [[ -z "$v" ]] || CI_TEST_COMMAND="$v"
  fi
  if [[ -z "$APP_STACK_CLI" ]]; then
    v="$(env_get APP_STACK "$ENV_FILE")"; [[ -z "$v" ]] || APP_STACK="$v"
  fi
  if [[ -z "$INTEGRATION_BRANCH_CLI" && -z "$PRODUCTION_BRANCH_CLI" && "$MAIN_ONLY" != true ]]; then
    ib="$(env_get INTEGRATION_BRANCH "$ENV_FILE")"
    pb="$(env_get PRODUCTION_BRANCH "$ENV_FILE")"
    sb="$(env_get SINGLE_BRANCH "$ENV_FILE")"
    if [[ -n "$ib" && -n "$pb" ]]; then
      INTEGRATION_BRANCH="$ib"
      PRODUCTION_BRANCH="$pb"
      SINGLE_BRANCH="${sb:-false}"
      PRESERVE_BRANCHES=true
    fi
  fi
fi

if [[ -z "$GH_REPO" ]] && git -C "$TARGET" remote get-url origin &>/dev/null; then
  origin="$(git -C "$TARGET" remote get-url origin)"
  if [[ "$origin" =~ github\.com[:/]([^/]+)/([^/.]+) ]]; then
    GH_REPO="${BASH_REMATCH[1]}/${BASH_REMATCH[2]%.git}"
    echo "Detected repo: $GH_REPO"
  fi
fi
[[ -n "$GH_REPO" ]] || read -r -p "GitHub repo (owner/name): " GH_REPO
[[ -n "$GH_REPO" ]] || { echo "error: --repo is required" >&2; exit 1; }

branch_exists() {
  git -C "$TARGET" show-ref --verify --quiet "refs/heads/$1" 2>/dev/null && return 0
  git -C "$TARGET" show-ref --verify --quiet "refs/remotes/origin/$1" 2>/dev/null
}

detect_branches() {
  if $MAIN_ONLY; then
    if branch_exists main; then PRODUCTION_BRANCH=main
    elif branch_exists master; then PRODUCTION_BRANCH=master
    else PRODUCTION_BRANCH="${PRODUCTION_BRANCH_CLI:-main}"
    fi
    INTEGRATION_BRANCH="$PRODUCTION_BRANCH"
    SINGLE_BRANCH=true
    return
  fi

  [[ -n "$PRODUCTION_BRANCH" ]] || {
    if branch_exists main; then PRODUCTION_BRANCH=main
    elif branch_exists master; then PRODUCTION_BRANCH=master
    else PRODUCTION_BRANCH=main
    fi
  }

  [[ -n "$INTEGRATION_BRANCH" ]] || {
    if branch_exists dev; then INTEGRATION_BRANCH=dev
    elif branch_exists develop; then INTEGRATION_BRANCH=develop
    else INTEGRATION_BRANCH="$PRODUCTION_BRANCH"
    fi
  }

  if [[ "$INTEGRATION_BRANCH" == "$PRODUCTION_BRANCH" ]] || ! branch_exists "$INTEGRATION_BRANCH"; then
    [[ "$INTEGRATION_BRANCH" != "$PRODUCTION_BRANCH" ]] && echo "Note: branch '$INTEGRATION_BRANCH' not found — single-branch mode."
    INTEGRATION_BRANCH="$PRODUCTION_BRANCH"
    SINGLE_BRANCH=true
  else
    SINGLE_BRANCH=false
  fi
}

if git -C "$TARGET" rev-parse --git-dir &>/dev/null; then
  $PRESERVE_BRANCHES || detect_branches
  if [[ "$INTEGRATION_BRANCH" != "$PRODUCTION_BRANCH" ]] && ! branch_exists "$INTEGRATION_BRANCH"; then
    echo "Note: branch '$INTEGRATION_BRANCH' not found — single-branch mode ($PRODUCTION_BRANCH)."
    INTEGRATION_BRANCH="$PRODUCTION_BRANCH"
    SINGLE_BRANCH=true
  fi
else
  PRODUCTION_BRANCH="${PRODUCTION_BRANCH:-main}"
  INTEGRATION_BRANCH="$PRODUCTION_BRANCH"
  SINGLE_BRANCH=true
fi
[[ -n "$INTEGRATION_BRANCH" ]] || INTEGRATION_BRANCH="$PRODUCTION_BRANCH"

detect_app_stack() {
  if [[ -n "$APP_STACK_CLI" ]]; then APP_STACK="$APP_STACK_CLI"; return; fi
  [[ -n "$APP_STACK" ]] && return
  if [[ -f "$TARGET/pubspec.yaml" ]]; then APP_STACK=mobile; else APP_STACK=web; fi
}
detect_app_stack
case "$APP_STACK" in
  web|mobile|both) ;;
  *) echo "error: --app-stack must be web|mobile|both (got: $APP_STACK)" >&2; exit 1 ;;
esac

IFS=',' read -ra TOOL_ARR <<<"$TOOLS"
WORKFLOW_TOOLS_LIST=""
for t in "${TOOL_ARR[@]}"; do
  t="${t// /}"
  case "$t" in
    cursor) WORKFLOW_TOOLS_LIST="${WORKFLOW_TOOLS_LIST}, Cursor" ;;
    antigravity) WORKFLOW_TOOLS_LIST="${WORKFLOW_TOOLS_LIST}, Antigravity" ;;
    codex) WORKFLOW_TOOLS_LIST="${WORKFLOW_TOOLS_LIST}, Codex" ;;
    claude) WORKFLOW_TOOLS_LIST="${WORKFLOW_TOOLS_LIST}, Claude Code" ;;
    gemini) WORKFLOW_TOOLS_LIST="${WORKFLOW_TOOLS_LIST}, Gemini CLI" ;;
    "") ;;
    *) echo "error: unknown tool '$t'" >&2; exit 1 ;;
  esac
done
WORKFLOW_TOOLS_LIST="${WORKFLOW_TOOLS_LIST#, }"
[[ -n "$WORKFLOW_TOOLS_LIST" ]] || WORKFLOW_TOOLS_LIST="AGENTS.md-compatible tools"

has_tool() {
  local want="$1" t
  for t in "${TOOL_ARR[@]}"; do [[ "${t// /}" == "$want" ]] && return 0; done
  return 1
}

export GH_REPO WORKFLOW_TOOLS_LIST CI_TEST_COMMAND INTEGRATION_BRANCH PRODUCTION_BRANCH SINGLE_BRANCH APP_STACK
export PROJECT_TITLE="${GH_REPO##*/}"

render_tpl() {
  local src="$1" dst="$2"
  mkdir -p "$(dirname "$dst")"
  python3 - "$src" "$dst" <<'PY'
import os, re, sys
from pathlib import Path

text = Path(sys.argv[1]).read_text()
Path(sys.argv[2]).write_text(re.sub(r"\{\{(\w+)\}\}", lambda m: os.environ.get(m.group(1), m.group(0)), text))
PY
}

export_snippet() {
  local snippet="$1" var="$2" tmp
  tmp="$(mktemp)"
  render_tpl "$KIT_DIR/templates/snippets/$snippet" "$tmp"
  export "$var"="$(cat "$tmp")"
  rm -f "$tmp"
}

if [[ "$SINGLE_BRANCH" == true ]]; then
  export_snippet git-deploy-single.md GIT_DEPLOY_SECTION
else
  export_snippet git-deploy-dual.md GIT_DEPLOY_SECTION
fi

declare -a MANIFEST_PATHS=()
MANIFEST_SEEN=" "

manifest_add() {
  local rel="$1"
  case "$MANIFEST_SEEN" in *" $rel "*) return 0 ;; esac
  MANIFEST_SEEN+="$rel "
  MANIFEST_PATHS+=("$rel")
}

hash_file() {
  if command -v sha256sum >/dev/null 2>&1; then
    sha256sum "$1" | cut -d' ' -f1
  else
    shasum -a 256 "$1" | cut -d' ' -f1
  fi
}

# True when the file exactly matches what the previous install wrote.
was_kit_file() {
  local rel="$1" mf="$TARGET/.workflow-kit/manifest" expected
  [[ -f "$mf" && -f "$TARGET/$rel" ]] || return 1
  expected="$(awk -F'\t' -v r="$rel" '$1==r {print $2; exit}' "$mf")"
  [[ -n "$expected" ]] || return 1
  [[ "$(hash_file "$TARGET/$rel")" == "$expected" ]]
}

kit_render() {
  local src="$1" rel="$2"
  manifest_add "$rel"
  if $DRY_RUN; then echo "  [dry-run] would write: $rel"; return 0; fi
  render_tpl "$src" "$TARGET/$rel"
}

kit_copy() {
  local src="$1" rel="$2"
  manifest_add "$rel"
  if $DRY_RUN; then echo "  [dry-run] would copy: $rel"; return 0; fi
  mkdir -p "$(dirname "$TARGET/$rel")"
  cp "$src" "$TARGET/$rel"
}

# One-time migration: old AGENTS.md kept project rules in a marker block.
migrate_project_specific() {
  local old="$TARGET/AGENTS.md" dest="$TARGET/docs/project-guidelines.md" content
  [[ -f "$old" && ! -f "$dest" ]] || return 0
  grep -q 'workflow-kit:project-specific:start' "$old" || return 0
  content="$(awk '/workflow-kit:project-specific:start/{f=1;next}/workflow-kit:project-specific:end/{f=0}f' "$old" \
    | grep -v '^[[:space:]]*<!--' | sed '/^[[:space:]]*$/d')"
  [[ -n "$content" ]] || return 0
  if $DRY_RUN; then
    echo "  [dry-run] would preserve old AGENTS.md project rules → docs/project-guidelines.md"
    return 0
  fi
  mkdir -p "$TARGET/docs"
  {
    echo "# Project guidelines"
    echo ""
    echo "Preserved from AGENTS.md during the kit v14 update. App-specific rules go here."
    echo ""
    printf '%s\n' "$content"
  } >"$dest"
  echo "  preserved old AGENTS.md project rules → docs/project-guidelines.md"
}

# Remove files from kit v13 and earlier, but only if they still carry a kit marker.
cleanup_legacy() {
  local rel abs f
  local legacy=(
    scripts/_load-config.sh
    scripts/README.md scripts/project-readme.md
    docs/github-workflow.md docs/agent-platforms.md docs/orchestrator-integration.md
    docs/updating-workflow-kit.md docs/uninstalling-workflow-kit.md
    docs/update-prompt.md docs/update-prompt.id.md
    docs/uninstall-prompt.md docs/uninstall-prompt.id.md
    .cursor/rules/github-issue-workflow.mdc .cursor/rules/code-principles.mdc
    .agents/rules/issue-workflow.md .agents/rules/code-principles.md
  )
  for f in "$TARGET"/scripts/gh-*.sh "$TARGET"/scripts/*.py "$TARGET"/.cursor/commands/*.md; do
    [[ -e "$f" ]] || continue
    legacy+=("${f#"$TARGET"/}")
  done

  for rel in "${legacy[@]}"; do
    abs="$TARGET/$rel"
    [[ -f "$abs" ]] || continue
    if grep -q 'solo-dev-ai-kit:managed\|solo-dev-ai-kit:partial-managed' "$abs" 2>/dev/null; then
      if $DRY_RUN; then echo "  [dry-run] would remove legacy: $rel"; else rm -f "$abs"; echo "  removed legacy: $rel"; fi
    fi
  done

  for rel in scripts .cursor/commands; do
    if [[ -d "$TARGET/$rel" ]] && [[ -z "$(ls -A "$TARGET/$rel" 2>/dev/null)" ]]; then
      $DRY_RUN || rmdir "$TARGET/$rel"
    fi
  done
}

seed_project_guidelines() {
  local dest="$TARGET/docs/project-guidelines.md"
  [[ -f "$dest" ]] && return 0
  if $DRY_RUN; then
    grep -q 'workflow-kit:project-specific:start' "$TARGET/AGENTS.md" 2>/dev/null && return 0
    echo "  [dry-run] would write: docs/project-guidelines.md"
    return 0
  fi
  mkdir -p "$TARGET/docs"
  cat >"$dest" <<'EOF'
# Project guidelines

App-specific rules for AI agents: architecture, conventions, business logic, do-not-touch areas. `AGENTS.md` points here and kit updates never overwrite this file.
EOF
}

$DRY_RUN && echo "→ DRY RUN — nothing will be written"
echo "→ Target: $TARGET"
echo "→ Repo: $GH_REPO"
echo "→ Tools: $WORKFLOW_TOOLS_LIST"
echo "→ App stack: $APP_STACK"
if [[ "$SINGLE_BRANCH" == true ]]; then
  echo "→ Branches: single ($PRODUCTION_BRANCH)"
else
  echo "→ Branches: $INTEGRATION_BRANCH → $PRODUCTION_BRANCH"
fi
$IS_UPDATE && echo "→ Existing install detected — settings merged from .workflow-kit.env"

if ! $DRY_RUN; then
  mkdir -p "$TARGET/.workflow-kit"
  [[ -f "$ENV_FILE" ]] && cp "$ENV_FILE" "$TARGET/.workflow-kit/env.backup"
fi

migrate_project_specific
cleanup_legacy

if $DRY_RUN; then
  echo "  [dry-run] would write: .workflow-kit.env"
else
  {
    echo "# Generated by solo-dev-ai-kit/bootstrap.sh — metadata only, no tokens."
    echo "GH_REPO=$GH_REPO"
    echo "INTEGRATION_BRANCH=$INTEGRATION_BRANCH"
    echo "PRODUCTION_BRANCH=$PRODUCTION_BRANCH"
    echo "SINGLE_BRANCH=$SINGLE_BRANCH"
    echo "CI_TEST_COMMAND=\"$CI_TEST_COMMAND\""
    echo "WORKFLOW_TOOLS=$TOOLS"
    echo "APP_STACK=$APP_STACK"
  } >"$TARGET/.workflow-kit.env"
  manifest_add ".workflow-kit.env"
fi

kit_render "$KIT_DIR/templates/AGENTS.md.tpl" "AGENTS.md"
kit_render "$KIT_DIR/templates/docs/kit.md.tpl" "docs/kit.md"
kit_render "$KIT_DIR/templates/docs/troubleshooting.md.tpl" "docs/troubleshooting.md"
kit_copy "$KIT_DIR/templates/docs/issue-body.example.md" "docs/issue-body.example.md"
kit_copy "$KIT_DIR/templates/docs/close-comment.example.md" "docs/close-comment.example.md"

if [[ -f "$TARGET/docs/how-to-run.md" && "$FORCE" != true ]]; then
  echo "  keep (exists): docs/how-to-run.md — use --force to overwrite"
elif $DRY_RUN; then
  echo "  [dry-run] would write: docs/how-to-run.md"
else
  render_tpl "$KIT_DIR/templates/docs/how-to-run.md.tpl" "$TARGET/docs/how-to-run.md"
  manifest_add "docs/how-to-run.md"
fi

seed_project_guidelines

if [[ ! -f "$TARGET/CHANGELOG.md" ]]; then
  if $DRY_RUN; then
    echo "  [dry-run] would write: CHANGELOG.md"
  else
    cat >"$TARGET/CHANGELOG.md" <<'EOF'
# Changelog

All notable changes to this project are documented here.

## [Unreleased]

### Added

### Changed

### Fixed
EOF
  fi
fi

if has_tool cursor; then
  kit_render "$KIT_DIR/agents/cursor/workflow.mdc.tpl" ".cursor/rules/workflow.mdc"
elif ! $DRY_RUN && was_kit_file ".cursor/rules/workflow.mdc"; then
  rm -f "$TARGET/.cursor/rules/workflow.mdc"
fi

if has_tool antigravity; then
  kit_render "$KIT_DIR/agents/antigravity/workflow.md.tpl" ".agents/rules/workflow.md"
elif ! $DRY_RUN && was_kit_file ".agents/rules/workflow.md"; then
  rm -f "$TARGET/.agents/rules/workflow.md"
fi

if has_tool claude; then
  kit_render "$KIT_DIR/agents/claude/CLAUDE.md.tpl" "CLAUDE.md"
elif ! $DRY_RUN && was_kit_file "CLAUDE.md"; then
  rm -f "$TARGET/CLAUDE.md"
fi

if has_tool gemini; then
  kit_render "$KIT_DIR/agents/gemini/GEMINI.md.tpl" "GEMINI.md"
  kit_copy "$KIT_DIR/agents/gemini/settings.json.tpl" ".gemini/settings.json"
elif ! $DRY_RUN; then
  if was_kit_file "GEMINI.md"; then rm -f "$TARGET/GEMINI.md"; fi
  if was_kit_file ".gemini/settings.json"; then rm -f "$TARGET/.gemini/settings.json"; fi
  [[ -d "$TARGET/.gemini" && -z "$(ls -A "$TARGET/.gemini" 2>/dev/null)" ]] && rmdir "$TARGET/.gemini"
fi

has_tool codex && echo "  Codex: uses AGENTS.md natively (no extra file)"

if $DRY_RUN; then
  echo "  [dry-run] would copy: .github/ISSUE_TEMPLATE/*"
else
  mkdir -p "$TARGET/.github/ISSUE_TEMPLATE"
  for f in "$KIT_DIR/.github/ISSUE_TEMPLATE/"*; do
    [[ -e "$f" ]] || continue
    cp "$f" "$TARGET/.github/ISSUE_TEMPLATE/"
    manifest_add ".github/ISSUE_TEMPLATE/$(basename "$f")"
  done
fi

if $DRY_RUN; then
  echo "  [dry-run] would write: .workflow-kit/manifest (${#MANIFEST_PATHS[@]} paths)"
  echo "  [dry-run] would write: .workflow-kit/installed (kit_version=$KIT_VERSION)"
else
  mkdir -p "$TARGET/.workflow-kit"
  {
    echo "# solo-dev-ai-kit manifest — path<TAB>sha256 at install time"
    echo "# Uninstall removes a file only when its hash still matches."
    for rel in "${MANIFEST_PATHS[@]}"; do
      printf '%s\t%s\n' "$rel" "$(hash_file "$TARGET/$rel")"
    done
  } >"$TARGET/.workflow-kit/manifest"

  {
    echo "kit_version=$KIT_VERSION"
    echo "tools=$TOOLS"
    echo "app_stack=$APP_STACK"
    echo "single_branch=$SINGLE_BRANCH"
    echo "installed_at=$(date -u +%Y-%m-%dT%H:%M:%SZ)"
  } >"$TARGET/.workflow-kit/installed"
fi

echo ""
if $DRY_RUN; then
  echo "Dry run complete — re-run without --dry-run to apply."
  exit 0
fi

echo "Done → $TARGET/AGENTS.md"
echo "Next: fill docs/how-to-run.md, add app rules to docs/project-guidelines.md."
