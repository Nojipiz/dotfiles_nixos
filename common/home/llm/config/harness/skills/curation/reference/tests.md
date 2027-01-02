# Tests

New tests must earn their place: they must not duplicate coverage that already exists, and they must actually fail without the change they claim to verify. Audit tests added or modified in the current change. Flag missing tests for changed behavior as well.

Search the **whole repository's test suite**, not just the changed test files.

## Patterns

### 1. Overlapping Tests

A new test overlaps when an existing test already asserts the **same behavior**, regardless of inputs or data. Different example values, different fixture names, or a different test file do not make it new coverage.

```
// Existing: src/retry.test.ts:40
test("retries up to max attempts", () => {
  expect(runWithRetry(failing, { maxAttempts: 3 })).toThrow();
  expect(failing).toHaveBeenCalledTimes(3);
});

// Bad new test in src/session/retry.spec.ts:12 — same behavior, different values
test("stops after three failures", () => {
  expect(runWithRetry(failing2, { maxAttempts: 5 })).toThrow();
  expect(failing2).toHaveBeenCalledTimes(5);
});
```

```
// Good: no duplicate — asserts behavior no existing test covers
test("resets attempt count after a successful retry", () => {
  // ...
});
```

**Detection:**

1. State the behavior the new test asserts (one sentence: input → outcome).
2. Search the repo's tests for that behavior: grep by test names, function names, and the exercised domain terms; read candidate test files.
3. If an existing test asserts the same behavior — even with different inputs — flag `[tests]` overlap and cite **both** tests as `path:line`.

**Suggested change:** delete the new test; if it adds a meaningful input/edge case, extend the existing test with that case instead. Never keep two tests for one behavior.

### 2. Test Does Not Verify the Change

A new test must prove the changed behavior: it passes with the change and fails without it.

**Red/green verification:**

1. Run the test on the change (green). Record the command and result.
2. Run the test with the change reverted, in a temporary `git worktree` (e.g. `git worktree add --detach /tmp/curation-red <base-commit>`), applying only the test from the change and running it against the unmodified source. Record the command and result. **Never modify the user's working tree**; remove the temporary worktree when done.
3. The test verifies the change only if it is **green with the change and red without it**. A test that stays green without the change exercises nothing the change altered — flag it.
4. If running is impossible (no test runner, missing services, expensive suite) or the revert cannot be isolated, fall back to static verification: trace the test's assertions to the changed lines and state whether the assertion would still hold without the change. Label the finding **static/unverified** — never claim red/green you did not run.

```
// Bad: passes before and after the change — never touches the new branch
test("accepts valid input", () => {
  expect(validate("ok")).toBe(true);
});

// Good: fails without the new rejection branch
test("rejects input above the configured limit", () => {
  expect(validate("x".repeat(limit + 1))).toMatchObject({ ok: false });
});
```

**Findings:**

- Test passes with and without the change → flag `[tests]`: it does not verify the change; suggest adding an assertion that exercises the changed behavior (or deleting it if it adds nothing).
- Test fails with the change → flag `[tests]`: the change is broken or the test is wrong; cite the failure and suggest either fixing the implementation or correcting the expectation, based on the spec.
- Test assertions are too weak to distinguish the changed behavior (e.g. only asserting "does not throw" when the change alters a returned value) → flag `[tests]` and suggest the specific assertion that would fail without the change.

### 3. Missing Test for Changed Behavior

If the change alters observable behavior (new branch, changed result, fixed bug) and adds no test that exercises it, flag `[tests]`.

- Exclude pure refactors that provably preserve behavior (renames, moves, extraction with identical semantics), formatting, docs, and config with no behavior change.
- Name the changed behavior and the specific test case that is missing.

**Suggested change:** add a test asserting the new/changed behavior; if a covering test already exists elsewhere, extend it rather than creating a duplicate.

## Rules

- Overlap is defined by behavior, not by inputs, names, or location. Cite both tests.
- Every verification claim cites the command run and its result, or is explicitly labeled static/unverified.
- Suggested changes are concrete: delete/merge/extend this test, add this assertion, add a test for this behavior.
