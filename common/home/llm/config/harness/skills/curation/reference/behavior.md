# Behavior

The change must do what the ticket/spec says — all of it, no more, no less. Audit the production code in the current change against the resolved spec. Quote the requirement; cite the code.

If the spec is missing or ambiguous about a requirement, stop and ask the user before continuing. Never invent requirements or assume intent.

## Patterns

### 1. Missing Requirement

The spec asks for something the change does not implement at all.

```
Spec: "Sessions expire after 24 hours of inactivity."

// Bad: expiry is never checked
def isSessionValid(session: Session): Boolean =
  session.token.nonEmpty
```

**Rule:** Check every explicit requirement and acceptance criterion in the spec. Flag each one that has no corresponding implementation.

**Suggested change:** name the missing requirement, quote it, and point to the function/flow where it belongs (with a small snippet when the behavior is clear).

### 2. Partial Implementation

Some paths implement the requirement, others do not — a branch, error path, platform, or edge case is missed.

```
Spec: "Retry transient failures up to 3 times; do not retry 4xx responses."

// Bad: retries everything, including 400s
if (isFailure(response)) retry()
```

**Rule:** Trace every branch and entry point the spec covers. A requirement implemented on the happy path but missing on an error path, or missing for one input variant named in the spec, is a partial implementation.

**Suggested change:** name the uncovered branch/case and the guard or behavior to add.

### 3. Behavior Contradicts the Spec

The code does the opposite of, or something different from, what the spec requires.

```
Spec: "Cancelled orders must not be charged."

// Bad: only completed orders skip charging
if (order.status == Completed) return
charge(order)
```

**Rule:** Compare the actual observable behavior (return values, state changes, side effects, order of operations) to the spec's wording. Flag anywhere they diverge, including defaults, limits, ordering, and error handling named in the spec.

**Suggested change:** state the spec requirement, the code line that violates it, and the behavior the code should produce.

### 4. Extra / Unrequested Behavior

The change adds behavior the spec does not ask for and that changes observable outcomes — new defaults, new side effects, new surface area, widened inputs accepted.

```
Spec: "Validate the email format on signup."

// Bad: also silently normalizes the address to lowercase before storing
```

**Rule:** Flag observable behavior the spec does not request when it changes outcomes users or callers can see, or when it could break callers outside the change. Ignore harmless internals (naming, structure) — those belong to `poetry`.

**Suggested change:** remove the unrequested behavior, or if it seems intended, ask the user whether the spec needs updating before keeping it.

### 5. Wrong Edge Case Against Spec

The main path matches the spec, but a boundary or edge case named by the spec behaves differently (empty input, zero, limit value, duplicate, concurrent call, missing record, first/last item).

```
Spec: "The first 10 items are free; item 11 onwards costs 1 each."

// Bad: off-by-one — charges item 10
if (index > 10) total += 1
```

**Rule:** For each boundary or condition the spec states, check the exact comparison. Boundaries are the most common mismatch; cite the spec wording and the comparison.

**Suggested change:** state the correct boundary/guard and show the corrected condition.

## Rules

- Every finding quotes the spec requirement and cites `path:line` for the offending code.
- Every explicit requirement is accounted for: implemented with matching behavior, or flagged.
- Do not duplicate `poetry` findings (naming, structure, comments). Judge behavior against the spec only.
- Suggested changes are concrete: name the function, the branch, and the behavior to add, remove, or correct.
