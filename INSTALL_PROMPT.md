# Install prompt — paste to your AI agent

Open your **app project** in Cursor/Claude Agent mode and paste the block below. **You do not need to run terminal commands yourself** — the agent runs them.

Adjust the `[brackets]`, then send.

---

Install **solo-dev-ai-kit** into this project. I am not running terminal commands — you run everything.

## Kit source

- Clone if missing: `https://github.com/sahibul-nf/solo-dev-ai-kit` → `~/solo-dev-ai-kit`
- Or use an existing path: `[path/to/solo-dev-ai-kit]`

## This project

| Setting | Value |
|---------|-------|
| **Target** | current workspace (the app — do not modify the kit repo) |
| **GitHub repo** | `[owner/repo]` or auto-detect from `git remote` |
| **AI tools** | `[cursor,antigravity]` or just `cursor` |
| **CI test command** | `[npm test / flutter test / pytest]` |
| **Stack** | `[web / mobile / both]` (auto: `pubspec.yaml` → mobile) |
| **Branches** | auto-detect, or `--main-only` |

## What you must do

1. Check prerequisites: `bash`, `git`, `python3`. Report anything missing.
2. Run bootstrap from the kit:

   ```bash
   /path/to/solo-dev-ai-kit/bootstrap.sh \
     --target . \
     --repo OWNER/REPO \
     --tools cursor,antigravity \
     --ci-test "npm test"
   ```

3. **Fill** `docs/how-to-run.md` — replace every `TBD`; delete the web or mobile section if N/A.
4. **Fill** `docs/project-guidelines.md` with this app's architecture, conventions, and do-not-touch areas (ask me if unsure).
5. **Smoke test triage** — *"Login redirect loop after token refresh"*: propose the issue title and body (with `## Acceptance criteria`). **Do not create the issue.** Show it to me and stop.
6. Summarize: files installed, any `--tools` skipped, and point to `docs/kit.md` + `docs/troubleshooting.md`.

Do **not** implement app features. Do **not** create GitHub issues, projects, or labels during install.

---

## Ultra-short

```text
Install solo-dev-ai-kit from [path/to/solo-dev-ai-kit] into this project with
--tools cursor,antigravity --ci-test "[cmd]". Fill docs/how-to-run.md and
docs/project-guidelines.md. Propose a triage issue body but do not create it.
No app coding.
```
