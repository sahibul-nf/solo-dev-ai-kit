# Engineering standards (read before implementing)

Applies to every code change, in any language. Goal: code a senior engineer would approve — simple, scalable, maintainable, testable.

If a rule cannot be followed, say why **before** writing code. Silent exceptions are not allowed.

## 1. Definition of done

A change is done only when:

- It has one clear responsibility and one reason to change.
- Business logic is testable without UI, database, or network.
- Tests cover the changed behavior and its error paths.
- Lint/typecheck pass with no new warnings.
- The diff is the smallest correct change; no drive-by refactors.
- The architecture contract in `docs/project-guidelines.md` is respected.

## 2. Design before code

Write a short design note when a change touches >1 file, adds user-facing behavior, or crosses a module boundary:

1. **Responsibilities** — what each new/changed unit owns.
2. **Interface** — inputs, outputs, errors.
3. **Failure modes** — bad input, timeout, empty data, partial failure.
4. **Test plan** — how each behavior will be proven.

Do not invent architecture. If `docs/project-guidelines.md` has no layer contract for the area, propose one and wait.

**Escalate before coding** when the change needs: a new dependency, a public API change, a data migration, a cross-module refactor, or a diff likely >400 lines / >8 files.

## 3. Structure

- Dependencies point one way: UI/entry → handler/controller → service → data access. Never skip or reverse a layer.
- Business rules live in services/domain functions — not in components, route handlers, or SQL strings.
- Keep the core pure. I/O (network, DB, filesystem, clock, randomness) sits at the edges behind a small adapter.
- Inject dependencies. No global mutable state, service locator in UI, or hidden singletons for business logic.
- One module, one responsibility. Name modules by domain; never create `utils/`, `helpers/`, or `manager` dumping grounds.
- No circular imports. No dead code. No commented-out code. No TODO without a reason and an owner.
- Duplication: tolerate the first copy, question the second, extract on the third. Do not abstract prematurely.

## 4. Budgets

| Item | Budget |
|---|---|
| Function length | ~40 lines soft; >60 must be split |
| Nesting depth | ≤3 |
| Parameters | ≤4; more → options object/struct |
| Cyclomatic complexity | ≤10 |
| File length | ~300 lines soft |
| Public exports per module | keep narrow |

A boolean parameter that switches behavior is a design smell — split it into two functions.

## 5. Naming and API

- Names reveal intent, not type: `remainingAttempts`, not `n`; `chargeCustomer`, not `process`.
- Keep the public surface as small as possible. Do not export internals for convenience.
- Explicit over clever: no nested ternaries, no magic numbers, no hidden side effects.
- A function either does something or answers something — not both.
- Errors and nullability are part of the interface; make them visible in the type.

## 6. Error handling

- Never swallow an error. Never log-and-continue as if the operation succeeded.
- Validate at the boundary (user input, external payloads); trust internal data after that.
- Separate user-facing messages from diagnostic details.
- Fail fast on programmer errors; return typed/structured errors for expected failures.
- Release resources (connections, files, subscriptions) on every path.

## 7. Testability

- Test behavior, not implementation details. A behavior-preserving refactor should keep tests green.
- One test, one reason to fail. Arrange → act → assert.
- Inject dependencies so tests use fakes. Do not mock what you do not own — wrap it behind an adapter first.
- Required for new logic: happy path + at least one error/edge path.
- Every bug fix ships with a regression test that fails before the fix.
- Deterministic tests only: no sleeps, no shared mutable fixtures, no ordering dependence.
- Prefer a few high-value integration tests at real boundaries over many brittle unit tests.
- Coverage is a signal, not a goal. Cover risky behavior.

## 8. Refactoring

- Green tests first, then refactor in small steps.
- Never mix a large reformat with a behavior change in one diff.
- Improve only what you touch (boy scout rule), not the whole codebase unless asked.
- Keep commits atomic: one coherent change per commit.

## 9. Spaghetti signals (stop and redesign)

- A file or function that needs a table of contents.
- A handler that validates, transforms, persists, and renders.
- Seven parameters, deep nesting, or copy-pasted branches.
- Business logic in a view/component; SQL or HTTP calls from UI.
- State duplicated across layers with no single source of truth.
- "Temporary" globals or an event bus used to avoid passing dependencies.
- Circular imports or a `utils` file everyone imports.

## 10. Self-review checklist (before PR)

- [ ] Each unit has one responsibility and one reason to change.
- [ ] Dependency direction matches the architecture contract.
- [ ] Business logic is testable without UI/DB/network.
- [ ] Error paths are handled and tested.
- [ ] No duplicated business rules.
- [ ] No dead code, debug logs, or commented-out blocks.
- [ ] No new dependency or public API change without approval.
- [ ] Lint/typecheck pass; tests pass.
- [ ] Diff is minimal and reviewable.

## 11. Examples

**God function → named steps**

```text
bad:  handleSubmit(form) { validate; map; save; notify; redirect; log }
good: validate(form) → toEntity(form) → repository.save(entity) → notify(...)
      handleSubmit = compose(validate, toEntity, save, notify)
```

**Business logic out of the UI**

```text
bad:  onTap: total = items.sum(price) * taxRate; setState(...)
good: onTap: total = pricingService.total(items); setState(total)
```

**Injected dependency → testable**

```text
bad:  class OrderService { db = Database.instance; }
good: class OrderService { OrderService(this.repository); }
      test: OrderService(FakeRepository())
```

**Test behavior, not implementation**

```text
bad:  expect(repository.saveCalls, 1)
good: expect(await service.place(order), OrderPlaced(...))
```

## 12. When to stop and ask

- The architecture contract is missing or ambiguous.
- A change requires a new dependency or a public API break.
- A data migration or destructive operation is involved.
- The fix needs a cross-module refactor.
- Requirements or acceptance criteria are unclear.
- The smallest correct change would exceed the budgets above.

State what is unclear, the options, and your recommendation.
