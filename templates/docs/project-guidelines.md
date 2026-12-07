# Project guidelines

App-specific rules for AI agents. `AGENTS.md` points here and kit updates **never overwrite this file**. Fill it once; the agent must ask when a section is missing instead of inventing architecture.

## Architecture contract

Define the layers for this app and which imports are allowed. Example:

| Layer | Path | May import |
|-------|------|------------|
| UI / entry | `TBD` | handler/controller only |
| Handler / controller | `TBD` | service only |
| Service / domain | `TBD` | data layer only |
| Data access | `TBD` | — |

Rules the agent must follow:

- Dependencies point one way (top → bottom). No layer skipping, no reverse imports.
- Business logic lives in service/domain, never in UI or route handlers.
- I/O is isolated in the data layer behind a small adapter.

## Conventions

- Language / framework: `TBD`
- Error / result pattern: `TBD` (exceptions, Result/Either, error codes)
- State management: `TBD`
- Naming: `TBD` (files, classes, tests)
- Formatting / lint config: `TBD`

## Testing

- Framework + command: `TBD`
- What must be tested: `TBD` (business rules, error paths, regressions)
- Test doubles: `TBD` (fakes, in-memory adapters)

## Domain rules

- `TBD` — business rules an agent must not break.

## Never touch

- `TBD` — generated files, migrations, vendored code, secrets.
