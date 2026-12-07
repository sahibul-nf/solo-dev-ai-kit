---
trigger: always_on
---

# Workflow pointer

Follow **`AGENTS.md`** in full — it is canonical. Do not duplicate rules here.

- Question → answer only.
- Tiny fix (≤1–2 files) → implement + self-verify, say *skipped issue*.
- Feature/bug without `#N` → triage only, no code, never set the card to **Ready**.
- `Implement #N` → implement → self-verify → PR `Fixes #N`; do not merge.
- *sudah work* → closing comment; merging closes the issue.

Board status is human-owned; GitHub Projects workflows sync it. Repo: `{{GH_REPO}}`
