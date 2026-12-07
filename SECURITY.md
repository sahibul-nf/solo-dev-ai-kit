# Security

## This repository

`solo-dev-ai-kit` is a **public template** — markdown rules, docs, and two shell installers only.

- **No API keys, tokens, or credentials** belong in this repo.
- **No client or production app code** — bootstrap targets are separate repositories.
- No workflow scripts call the network. `bootstrap.sh` and `uninstall-workflow-kit.sh` only read/write local files.
- `gh` is used only by your AI agent when you ask it to create issues/PRs; credentials stay on your machine (`gh auth login`).

If you find a security issue in this kit, open a [private security advisory](https://github.com/sahibul-nf/solo-dev-ai-kit/security/advisories/new). Do not post exploit details in public issues.

## After you bootstrap a project

Files written into **your app repo** by `bootstrap.sh`:

| File | Safe to commit? | Notes |
|------|-----------------|-------|
| `AGENTS.md`, platform stubs, rules | Yes | Instructions only |
| `docs/*` | Yes* | Replace `TBD`; no secrets |
| `.workflow-kit.env` | Yes | Repo/branch names, tool list — **no tokens** |
| `.workflow-kit/` | Yes | Manifest (paths + hashes) and version |
| `.github/ISSUE_TEMPLATE/` | Yes | Issue forms |
| `docs/how-to-run.md` | Yes* | Test accounts: use throwaway creds only |

\*If you add custom secrets to `.workflow-kit.env`, **do not commit** — use `.workflow-kit.local.env` (gitignored) or environment variables instead.

### Never commit to any repo

- `.env` with API keys, database URLs with passwords, `GH_TOKEN`, `SUPABASE_*` secrets
- `credentials.json`, `*.pem`, `*.key`
- Editor files containing auth tokens (keep them gitignored)

### `gh` authentication

- Tokens live in the **system keyring** / `gh` config on your device — not in this kit.
- Use `gh auth status` to verify; never paste tokens into chat or commit them.

## Dependency surface

This kit is **bash + markdown + templates** (no `npm`, `pub`, or lockfiles). `bootstrap.sh` uses `python3` (standard library only) to render `{{VARIABLES}}`. Your **target app** keeps its own dependency security practices.
