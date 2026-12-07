# Troubleshooting ({{PROJECT_TITLE}})

## `gh: authentication required`

```bash
gh auth status
gh auth login
```

## New issue is not on the Project board

Enable the native workflow: open the Project → **Settings → Workflows → Auto-add to project** and pick this repository. No script needed.

## Board status does not move after closing / merging

Enable **Item closed → Done** and **Pull request merged → Done** in Project → Settings → Workflows. Status changes are a human or GitHub-native job — agents do not script the board.

## "Ready" column

There is no automatic authorization. A human drags the card to **Ready** (or says *Implement #N* in chat). Labels never authorize work.

## Issue stuck open after the PR merged

The PR body must contain `Fixes #N`. If it merged without it, close the issue manually in the GitHub UI.

## Agent verifies too much (token usage)

- Default: AC scope only — not the full app.
- Say *max 2 rounds for #12* for one issue.
- Full E2E only when you explicitly ask for it.

## UI verification cannot reach the app

Fill in `docs/how-to-run.md` — start command and local URL (or emulator/test commands). Start the app before asking for verification.

## Kit update or uninstall

See `docs/kit.md`. Use `--dry-run` first; your `docs/project-guidelines.md` and `docs/how-to-run.md` are preserved.
