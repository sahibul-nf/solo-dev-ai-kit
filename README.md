# Solo Dev + AI Workflow Kit

Markdown-first workflow for **issue triage → implement on approval → close after QA**, for one dev working with AI agents.

**Kit releases:** [CHANGELOG.md](CHANGELOG.md) (`kit_version` in `.workflow-kit/installed`).

## Why markdown only

AI agents already read `AGENTS.md`, rules, and skills. That is the whole product:

- **`AGENTS.md`** — canonical workflow (one file, no duplication)
- **thin platform stubs** — Cursor rule, Antigravity rule, `CLAUDE.md`, `GEMINI.md`
- **`docs/skills/engineering-standards.md`** — design gate, structure rules, budgets, testability, self-review checklist
- **a few short docs** — project guidelines, how-to-run, kit maintenance, troubleshooting

There are **no workflow scripts**. Board status is kept in sync by **GitHub Projects' native workflows** (auto-add, item closed → Done, PR merged → Done). No `gh-*` scripts, no labels-as-authorization, no board automation code. The only shell is the installer and uninstaller.

## Platform files

| Platform | Official file | This kit installs |
|----------|---------------|-------------------|
| **Codex / AGENTS.md standard** | `AGENTS.md` | Uses root `AGENTS.md` only |
| **Cursor** | `AGENTS.md` + `.cursor/rules/*.mdc` | Thin router rule |
| **Antigravity** | `.agents/rules/*.md` | Thin pointer (`trigger: always_on`) |
| **Claude Code** | `CLAUDE.md` | Stub → `AGENTS.md` |
| **Gemini CLI** | `GEMINI.md` / `AGENTS.md` | `.gemini/settings.json` + stub |

Default `--tools` is `cursor`. Add others only if you use them:
`--tools cursor,antigravity,codex,claude,gemini`.

## Install

### Via AI prompt (recommended)

Open your **app project** in Cursor/Claude Agent mode and paste:

- **[INSTALL_PROMPT.md](INSTALL_PROMPT.md)** (English)
- **[INSTALL_PROMPT.id.md](INSTALL_PROMPT.id.md)** (Bahasa Indonesia)

Or paste this one-liner:

```text
Clone https://github.com/sahibul-nf/solo-dev-ai-kit, bootstrap it into this project
(--tools cursor,antigravity), fill docs/how-to-run.md, and propose a triage issue
without creating it. I won't run terminal commands — you do.
```

### Via terminal

```bash
git clone https://github.com/sahibul-nf/solo-dev-ai-kit.git
cd solo-dev-ai-kit

./bootstrap.sh \
  --target /path/to/my-app \
  --repo you/my-app \
  --tools cursor,antigravity \
  --ci-test "npm test"
```

Prerequisites: `bash`, `git`, `python3` (for template rendering). `gh` is optional — used only by the agent when you ask it to create issues/PRs.

## What gets installed

```
your-project/
├── AGENTS.md                     # Canonical workflow
├── docs/
│   ├── project-guidelines.md     # Your app rules + architecture contract — never overwritten
│   ├── how-to-run.md             # Replace TBD — dev URL / emulator / tests / lint
│   ├── kit.md                    # Update / uninstall
│   ├── troubleshooting.md
│   ├── issue-body.example.md
│   ├── close-comment.example.md
│   └── skills/
│       └── engineering-standards.md   # Code quality gate the agent reads before coding
├── .cursor/rules/workflow.mdc    # if cursor
├── .agents/rules/workflow.md     # if antigravity
├── CLAUDE.md                     # if claude (stub)
├── GEMINI.md + .gemini/          # if gemini
├── .workflow-kit.env             # repo/branch/tools metadata (safe to commit)
├── .workflow-kit/                # manifest + installed version
└── .github/ISSUE_TEMPLATE/       # bug + feature templates with AC
```

## Workflow

```
triage → card in Backlog → (human) Ready → implement + self-verify → PR → human review
        → merge (Fixes #N closes the issue) → GitHub workflow sets Done
```

1. **Triage** — describe work; agent checks duplicates, creates an issue with `## Acceptance criteria`, leaves it in **Backlog**, stops.
2. **Implement** — say `Implement #N`, or drag the card to **Ready** for autonomous pickup. Agent implements on `feat/#N-slug`, self-verifies **AC scope only**, opens a PR `Fixes #N`.
3. **Close-out** — human reviews and merges; say *sudah work*. Agent posts a closing comment. The merge closes the issue and the native workflow moves the card to **Done**.

**Authorization:** human-owned card status (**Ready**) or an explicit `Implement #N` in chat. Labels are metadata only.

**Board automation** (one-time, in GitHub UI): Project → Settings → Workflows → enable *Auto-add to project*, *Item closed → Done*, *Pull request merged → Done*.

## Code quality — three gates

Workflow alone does not prevent spaghetti. `docs/skills/engineering-standards.md` adds three sequential gates the agent must pass on every code change:

1. **Design gate** (before code) — for >1 file or new behavior, write responsibilities, interface, failure modes, and a test plan. Missing layer contract → ask, do not invent.
2. **Structure + budgets** (while coding) — one-way dependencies, business logic in services not UI, injected dependencies, function ~40 lines, nesting ≤3, ≤4 params, complexity ≤10, file ~300 lines, no dead/duplicated logic.
3. **Self-review + tests** (before PR) — checklist, happy path + error paths, regression test for every bug fix, lint/typecheck clean, minimal diff.

The layer contract is filled once in `docs/project-guidelines.md` (never overwritten on update). Lint/typecheck commands live in `docs/how-to-run.md`.

## Update

```bash
cd /path/to/solo-dev-ai-kit && git pull

./bootstrap.sh --target /path/to/my-app --dry-run   # preview
./bootstrap.sh --target /path/to/my-app             # apply
```

Settings in `.workflow-kit.env` are merged automatically. `AGENTS.md` and kit docs are refreshed; `docs/project-guidelines.md` and `docs/how-to-run.md` are preserved.

## Uninstall

```bash
./uninstall-workflow-kit.sh --target /path/to/my-app --dry-run
./uninstall-workflow-kit.sh --target /path/to/my-app
```

Removes only files whose content still matches the install manifest — anything you edited is kept. Never touches GitHub issues, boards, labels, or app code.

## Flags

| Flag | Default | Description |
|------|---------|-------------|
| `--target` | cwd | Project directory |
| `--repo` | from `git remote` | `owner/name` |
| `--tools` | `cursor` | `cursor,antigravity,codex,claude,gemini` |
| `--ci-test` | `run tests` | Test command in docs |
| `--app-stack` | auto | `web` · `mobile` · `both` |
| `--integration-branch` | auto | Uses `dev`/`develop` if present |
| `--production-branch` | `main` | Deploy branch |
| `--main-only` | off | Single branch |
| `--force` | off | Overwrite `docs/how-to-run.md` |
| `--dry-run` | off | Show changes, write nothing |

## Security

Templates and two shell installers only — **no secrets** in this repo. With your app project:

- `.workflow-kit.env` holds repo/branch names only — safe to commit. Never put tokens there.
- `gh` auth stays on your device (`gh auth login`).
- Report issues: [Security Advisories](https://github.com/sahibul-nf/solo-dev-ai-kit/security/advisories/new). See [SECURITY.md](SECURITY.md).

## Origin

Workflow patterns from solo-dev production practice; maintained separately from client repos.
