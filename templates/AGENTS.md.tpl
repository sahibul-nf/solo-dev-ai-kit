# Agent guide ({{PROJECT_TITLE}})

**Canonical instructions for every AI tool.** Platform files only point here — do not duplicate rules.

| Tool | File in this repo |
|------|-------------------|
| Codex / AGENTS.md standard | `AGENTS.md` (this file) |
| Cursor | `AGENTS.md` + `.cursor/rules/workflow.mdc` (thin router) |
| Antigravity | `.agents/rules/workflow.md` (`trigger: always_on`) |
| Claude Code | `CLAUDE.md` (stub) |
| Gemini CLI | `GEMINI.md` + `.gemini/settings.json` (stub) |

**Project-specific rules:** `docs/project-guidelines.md` — owned by you; kit updates never overwrite it. Read it before coding.

| Repo | CI test | Stack | Tools |
|------|---------|-------|-------|
| `{{GH_REPO}}` | `{{CI_TEST_COMMAND}}` | `{{APP_STACK}}` | {{WORKFLOW_TOOLS_LIST}} |

## Intent router

Classify every message before acting.

| Intent | Action |
|--------|--------|
| Question / exploration | Answer only — no issue, no code |
| **Tiny** (typo, copy, one-file CSS, obvious fix) | Implement + self-verify; say *skipped issue* |
| Feature / bug / improvement without `#N` | **Phase 1 — triage only** → stop |
| `Implement #N` / `kerjakan #N` / `LGTM #N` | **Phase 2 — implement** |
| *works* / *ok* / *sudah work* for `#N` | **Phase 3 — close-out** |
| `update workflow kit` / `/update` | Follow `docs/kit.md` |
| `uninstall workflow kit` / `/uninstall` | Follow `docs/kit.md` |

**Tiny** = one clear outcome, ≤1–2 files, no new behavior contract. When unsure, triage instead.

**Skip triage:** user names `#N`, says *skip issue* / *just fix*, or asks a question only.

## Board (GitHub Projects)

Columns: **Backlog → Ready → In Progress → Review → Done** (rename GitHub's default `Todo` to `Backlog` and add `Ready` + `Review` in the UI once — no script needed).

- **Ready** means the human authorized AI implementation. Never move a card there yourself.
- Board upkeep is **GitHub-native**: enable *Auto-add to project*, *Item closed → Done*, and *Pull request merged → Done* in Project → Settings → Workflows. Do not script board updates; move cards in the GitHub UI when needed.
- Labels are metadata only (`bug`, `enhancement`, `priority:*`). A label never authorizes work.
- Chat authorization (`Implement #N`) is enough for an interactive session; the **Ready** column is for work picked up without you in the chat.

## Engineering standards (non-negotiable)

Read `docs/skills/engineering-standards.md` before implementing. It defines the definition of done, design gate, structure rules, budgets, testability, and the self-review checklist.

In short:

- **Design first** for >1 file or new behavior: responsibilities, interface, failure modes, test plan.
- **Respect the layer contract** in `docs/project-guidelines.md`. Missing contract → propose one, do not invent.
- **Business logic in services/domain** — never in UI, route handlers, or SQL strings. Inject dependencies; no global mutable state.
- **Budgets**: function ~40 lines, nesting ≤3, ≤4 parameters, complexity ≤10, file ~300 lines. Split before exceeding.
- **Tests required** for changed behavior and error paths; every bug fix gets a regression test.
- **Ask before**: new dependency, public API change, migration/destructive operation, cross-module refactor, or a diff >400 lines / >8 files.
- **Before PR**: self-review checklist, lint/typecheck, and tests must pass.

## Phase 1 — Triage (no coding)

1. Investigate the codebase (read-only).
2. Check for duplicates:

   ```bash
   gh issue list --repo {{GH_REPO}} --state open --search "<keywords>"
   ```

3. Write the body from `docs/issue-body.example.md`. It **must** contain `## Acceptance criteria` with at least one `- [ ]` line.
4. Create the issue:

   ```bash
   gh issue create --repo {{GH_REPO}} \
     --title "[Bug]: …" --body-file /tmp/issue.md \
     --label bug --label priority:medium
   ```

   No `gh`? Create it in the GitHub web UI with the same body.
5. Leave it in **Backlog**. Never move it to **Ready**.
6. Reply with the issue URL and stop: *"Review it; drag to Ready (or say Implement #N) when you want it done."*

## Phase 2 — Implement

1. Read the issue and its acceptance criteria. If the work is high-risk or ambiguous (see boundaries), comment on the issue and stop — do not guess.
2. **Design first** — read `docs/skills/engineering-standards.md`. For >1 file or new behavior, write a short note: responsibilities, interface, failure modes, test plan. If the layer contract is missing in `docs/project-guidelines.md`, propose it and wait.
3. Branch: `feat/#N-slug` or `fix/#N-slug` (or a worktree if the user asks). Smallest correct change; no unrelated refactors.
4. Implement within the structure and budgets. Update `CHANGELOG.md` (`## [Unreleased]`) if the change is user-facing.
5. **Tests** — add or update tests for the changed behavior and its error paths. A bug fix ships with a regression test.
6. **Self-review** — run the checklist in the engineering standards, then lint/typecheck from `docs/how-to-run.md`.
7. **Self-verify** — see below. Required before saying *siap QA*.
8. Open a PR with `Fixes #N` in the body. Commit/push only when the user asks. **Do not merge.**
9. Report: what changed, evidence per AC, PR link.

Move the card to **In Progress** / **Review** yourself only if asked; otherwise the human and GitHub workflows handle the board.

## Autonomy boundaries

**May implement autonomously:** UI fixes and small UI features, CRUD, validation, tests, docs, typing improvements, small refactors, straightforward bugs with clear AC.

**Ask a human first** (comment + stop; do not guess): auth/authorization architecture, payments/billing, secrets/credentials, production infrastructure, destructive data operations, production-impacting migrations, large architecture or dependency changes, unclear or ambiguous AC.

When blocked, state: what is ambiguous, what decision is needed, the options, and what you need from the human.

## Phase 3 — Close-out (human QA)

Triggers: user confirms *works* / *ok* / *sudah work* for `#N`.

1. Verify the AC against code/commits (read-only).
2. Write a closing comment from `docs/close-comment.example.md` and post it:

   ```bash
   gh issue comment N --repo {{GH_REPO}} --body-file /tmp/close-N.md
   ```

   No `gh`? Post the same comment in the web UI.

3. The merge is what closes the issue: the PR body contains `Fixes #N`, so merging closes it and the native *Item closed → Done* workflow moves the card. If the PR was already merged and the issue is still open, close it in the UI.
4. Never close an issue before the human confirms it works.

## Self-verify

A task is done only when **all** of these hold:

- Tests cover the changed behavior and its error paths; a bug fix has a regression test.
- Lint and typecheck pass with no new warnings.
- The self-review checklist in `docs/skills/engineering-standards.md` passed.
- The diff is minimal and matches the layer contract.
- There is evidence for every acceptance criterion.

Verify **only the issue's acceptance criteria** — one evidence item per `- [ ]` line. State the scope first: *Scope: AC #N only.*

- **Prefer automated tests** (`{{CI_TEST_COMMAND}}` or a focused subset). Screenshots alone are not evidence.
- **Web UI:** start the app from `docs/how-to-run.md`, run the minimal flow that proves the AC. Open the full app only when asked.
- **Mobile UI:** automated `flutter test` / integration tests first; a device/simulator check only for AC that needs it.
- **Non-UI:** tests, lint/typecheck from `docs/how-to-run.md`, real API calls including error paths named in the AC.
- If a tool (browser, simulator) is unavailable, report what you verified and what you could not.

**Loop gate:** max **3 rounds** per task (user can override for one issue: *max 2 rounds for #12*). Each round needs a new hypothesis. Stop early if all AC pass, the same failure happens twice, a blocker appears, or the remaining gap is taste — the human decides.

Report pass/fail per AC with the evidence, then wait for human QA.

## Git & deploy

{{GIT_DEPLOY_SECTION}}

Before merging or pushing, run `git branch -a`. Use `.workflow-kit.env` for branch names; never invent branches.

## Changelog (`CHANGELOG.md`)

- `## [Unreleased]` — user-relevant changes on the integration branch.
- Version blocks — what shipped on `{{PRODUCTION_BRANCH}}`.
- Use `### Added` / `### Changed` / `### Fixed` / `### Removed`.

## Cost & context

- One issue per execution; no backlog draining, no autonomous loops.
- Smallest capable model; escalate only when stuck.
- Minimal context — AC scope lock; avoid full-app exploration unless asked.

## Kit maintenance

Update or uninstall by re-running the kit, not by hand-editing kit files. See `docs/kit.md`.

## Related

- `docs/skills/engineering-standards.md` — code quality, structure, tests, self-review
- `docs/project-guidelines.md` — your app-specific rules (never overwritten)
- `docs/how-to-run.md` — dev URL, emulator, test commands
- `docs/kit.md` — update / uninstall
- `docs/troubleshooting.md` — common problems
- `docs/issue-body.example.md` — issue template with AC
- `docs/close-comment.example.md` — Phase 3 comment template
