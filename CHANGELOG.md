# Changelog

All notable changes to **solo-dev-ai-kit** (the kit repo) are documented here.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).

## How this relates to your app project

After bootstrap, your app records the installed version in `.workflow-kit/installed` (`kit_version=N`). When you update, compare that number to the sections below (or run `git pull` in your kit clone and read this file).

App projects also get a separate `CHANGELOG.md` (from the kit template) for **your product** — this file is only for **workflow kit** releases.

## [Unreleased]

### Added

### Changed

### Fixed

## [15] — 2026-12-08

**Engineering standards.** The kit now enforces code quality, not just workflow: AI-written code must be structured, testable, and reviewed before a PR.

### Added

- `docs/skills/engineering-standards.md` — definition of done, design gate, layer/structure rules, concrete budgets (function ~40 lines, nesting ≤3, ≤4 params, complexity ≤10), naming/API, error handling, testability, refactoring discipline, spaghetti signals, self-review checklist, good/bad examples, and stop-and-ask triggers.
- richer `docs/project-guidelines.md` seed — architecture contract table, conventions, testing, domain rules, and never-touch areas. Agents must ask when a section is empty instead of inventing architecture.
- **Lint command** and **Typecheck command** rows in `docs/how-to-run.md` so quality gates can be verified.

### Changed

- `AGENTS.md` gains an **Engineering standards (non-negotiable)** section, a design-first step and explicit tests/self-review in Phase 2, and a stricter self-verify definition of done (tests + lint/typecheck + minimal diff).
- Self-verify for non-UI work now always runs lint/typecheck, not only when contracts change.
- `bootstrap.sh` installs the new skill and seeds the richer guidelines template.

## [14] — 2026-12-07

**Markdown-first rewrite.** The kit now ships rules and docs only; workflow scripts were removed because GitHub Projects already syncs the board natively and AI agents only need `AGENTS.md` + rules.

### Removed

- All `scripts/gh-*.sh` (triage, status, close, setup, labels, UI check).
- Board automation scripts: `gh-setup-project.sh`, `gh-configure-project.sh`, `gh-ensure-project-status*.sh`, `gh-set-issue-status.sh`.
- Managed-file marker system: `kit-managed.py`, `verify-kit-managed.sh`, `merge-agents-md.py`, `extract-agents-project-specific.py`.
- Six-column Status model and `Priority`/`Focus` board fields with label sync. Board columns are now `Backlog → Ready → In Progress → Review → Done`, maintained by human + GitHub Projects workflows.
- `reasoning:*`, `complexity:*`, `ai-needs-human`, `client-facing` labels and `--client-reports` / `--extra-labels` / `--run-github-setup` / `--project-title` / `--verify-max-rounds` flags.
- Cursor slash commands (`.cursor/commands/*`) and duplicated `code-principles` files — routing lives in one rule + `AGENTS.md`.
- Docs: `github-workflow.md`, `agent-platforms.md`, `orchestrator-integration.md`, `updating-workflow-kit.md`, `uninstalling-workflow-kit.md`, `update-prompt*.md`, `uninstall-prompt*.md`, `scripts/README.md`.
- Root prompts: `MASTER_PROMPT.md`, `UPDATE_PROMPT*.md`, `UNINSTALL_PROMPT*.md` (update/uninstall now live in `docs/kit.md`).

### Changed

- `AGENTS.md` is fully kit-owned and refreshed on update. Project rules live in `docs/project-guidelines.md`, which is never overwritten — this replaces the AGENTS.md merge/extract parsers.
- Uninstall uses `path<TAB>sha256` in `.workflow-kit/manifest`; modified files are kept without marker files.
- Install target markdown per project dropped from ~1,300 lines to ~350.
- Default `--tools` is now `cursor` (previously all five platforms).
- Bootstrap no longer calls GitHub; it is a local file renderer.
- One-time migration: old `AGENTS.md` project-specific block is moved to `docs/project-guidelines.md`.

## [13] — 2026-10-05

### Added

- Issue labels `reasoning:low`, `reasoning:medium`, `reasoning:high`, `reasoning:xhigh` — suggested LLM reasoning tier (metadata). Distinct from board **Priority** (High/Medium/Low urgency).
- Triage sets exactly one `reasoning:*` label (default `reasoning:medium`).

## [12] — 2026-09-17

### Added

- `solo-dev-ai-kit:managed` markers on kit-generated files (`partial-managed` on `AGENTS.md`).
- `.workflow-kit/manifest` written on bootstrap; uninstall removes paths only when markers are still present.
- `scripts/kit-managed.py` and `scripts/verify-kit-managed.sh` for stamping and auditing.
- Gemini `settings.json` `_solo_dev_ai_kit` metadata key.

### Changed

- `uninstall-workflow-kit.sh` prefers manifest + markers; `--legacy-allowlist` for pre-v12 installs.
- Bootstrap registers every installed path and copies `scripts/*.py` into app projects.

## [11] — 2026-09-17

### Added

- `uninstall-workflow-kit.sh` for safe **local** removal (no GitHub board/issues/labels).
- `UNINSTALL_PROMPT.md` / `.id`, `docs/uninstall-prompt.md`, `/uninstall` Cursor command.
- `scripts/extract-agents-project-specific.py` — preserve custom `AGENTS.md` blocks → `docs/project-guidelines.md`.

## [10] — 2026-09-17

### Added

- Orchestrator-friendly **Project Status** columns: Ready for AI, AI Working, AI Review, Human Review (additive; existing Todo / In Progress / QA kept).
- Extended `gh-set-issue-status.sh` keys and fallbacks; `gh-ensure-project-status.sh`.
- Labels `complexity:*`, `ai-blocked`, `ai-needs-human` (metadata only — not authorization).
- `docs/orchestrator-integration.md` and AGENTS.md contract (Status vs labels, autonomy, cost).

### Changed

- `/triage` and docs: **Ready for AI** is set via board Status only, not labels.

## [9] — 2026-09-02

### Added

- `scripts/merge-agents-md.py` — re-bootstrap refreshes kit sections in `AGENTS.md` while keeping project-specific `##` blocks.

### Changed

- Bootstrap merges `AGENTS.md` on update instead of skipping when the file exists.

## [8] — 2026-09-02

### Added

- Safe re-bootstrap: merge existing `.workflow-kit.env` (preserves `GH_PROJECT_NUM`, branches, tools).
- `--dry-run` on `bootstrap.sh`; `.workflow-kit/env.backup` before env rewrite.
- `UPDATE_PROMPT.md` / `.id`, `docs/update-prompt.md`, `/update` command, `docs/updating-workflow-kit.md`.

### Changed

- `docs/how-to-run.md` still preserved on update unless `--force`.

## [4] — 2026-08-31

### Added

- Self-verify loop (`VERIFY_MAX_ROUNDS`), `gh-check-ui-tools.sh`, stronger board automation.
- Install prompts (`INSTALL_PROMPT.md`), intent routing in `AGENTS.md`, expanded workflow docs.

### Changed

- `kit_version` tracking in `.workflow-kit/installed`.

## [3] — 2026-06-20

### Added

- Initial portable kit: `bootstrap.sh`, canonical `AGENTS.md`, multi-platform agents (Cursor, Antigravity, Codex, Claude, Gemini).
- GitHub scripts (`gh-triage-issue.sh`, project setup, labels, issue templates).
- Single vs dual branch detection; `SECURITY.md` and env-file guidance (no secrets in repo).
