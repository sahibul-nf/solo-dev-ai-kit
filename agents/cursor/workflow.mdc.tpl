---
description: Route to AGENTS.md — classify intent before acting.
alwaysApply: true
---

# Workflow router

**`AGENTS.md` is canonical. Read it in full; do not duplicate its rules here.**

1. **Classify intent** — question · tiny fix · triage · implement `#N` · close-out · kit update.
2. **Question** → answer only. No issue, no code.
3. **Tiny** (≤1–2 files, obvious) → implement + self-verify; say *skipped issue*.
4. **Feature/bug without `#N`** → Phase 1 triage only. No code. Never move the card to **Ready**.
5. **`Implement #N` / `kerjakan #N`** → Phase 2: implement → self-verify → PR with `Fixes #N`. Do not merge.
6. **`sudah work` / `ok` for `#N`** → Phase 3: post the closing comment; the merge closes the issue.
7. **`update` / `uninstall workflow kit`** → follow `docs/kit.md`.

Board status is human-owned. GitHub Projects workflows keep it in sync — never script the board.

Repo: `{{GH_REPO}}`
