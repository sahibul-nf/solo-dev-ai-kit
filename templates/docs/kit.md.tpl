# Workflow kit ({{PROJECT_TITLE}})

This project uses **solo-dev-ai-kit**: markdown rules for AI agents plus thin platform stubs. No workflow scripts, no board automation scripts — GitHub Projects handles board sync natively.

## Install (once per project)

```bash
git clone https://github.com/sahibul-nf/solo-dev-ai-kit.git ~/solo-dev-ai-kit

~/solo-dev-ai-kit/bootstrap.sh \
  --target . \
  --repo {{GH_REPO}} \
  --tools cursor,antigravity \
  --ci-test "{{CI_TEST_COMMAND}}" \
  --app-stack {{APP_STACK}}
```

Or paste `INSTALL_PROMPT.md` into Cursor/Claude and let the agent run it.

## Update

Run from the app project root:

```bash
cd ~/solo-dev-ai-kit && git pull

# Preview
~/solo-dev-ai-kit/bootstrap.sh --target . --dry-run

# Apply
~/solo-dev-ai-kit/bootstrap.sh --target .
```

Settings in `.workflow-kit.env` (repo, branches, tools, stack, CI command) are merged automatically. Pass a flag only to override.

| Always refreshed (kit-owned) | Never overwritten |
|------------------------------|-------------------|
| `AGENTS.md` | `docs/project-guidelines.md` |
| `.cursor/rules/`, `.agents/rules/`, `CLAUDE.md`, `GEMINI.md`, `.gemini/` | `docs/how-to-run.md` (unless `--force`) |
| `docs/kit.md`, `docs/troubleshooting.md`, `docs/issue-body.example.md`, `docs/close-comment.example.md` | Your app source code |
| `docs/skills/` (read on demand) | |
| `.github/ISSUE_TEMPLATE/` | |

Put app-specific rules in `docs/project-guidelines.md` — `AGENTS.md` reads it and kit updates leave it alone.

## Uninstall (local files only)

```bash
# Preview
~/solo-dev-ai-kit/uninstall-workflow-kit.sh --target . --dry-run

# Apply
~/solo-dev-ai-kit/uninstall-workflow-kit.sh --target .
```

- Removes only files listed in `.workflow-kit/manifest` whose content is **unchanged** since install. Files you edited are kept.
- Always keeps `docs/how-to-run.md` and `docs/project-guidelines.md`.
- Does **not** touch GitHub issues, the Project board, labels, PRs, or app code.

Flags: `--keep-agents` (leave `AGENTS.md`), `--dry-run`.

## Kit-owned vs yours

| Kit-owned (safe to overwrite on update) | Yours (never touched) |
|------------------------------------------|------------------------|
| `AGENTS.md`, platform stubs, rules | `docs/project-guidelines.md` |
| kit docs, issue templates | `docs/how-to-run.md` |
| `.workflow-kit.env` metadata | app source, `CHANGELOG.md` |

To stop a kit file from being managed, edit it — the uninstall hash check will treat it as yours and keep it.
