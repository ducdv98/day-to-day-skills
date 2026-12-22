---
name: tdd
description: Use for test-first features and bug fixes, red-green-refactor requests, or integration coverage for existing behavior.
---

# Test-Driven Development

Use this skill to test behavior at agreed public seams. Apply the test design guidance in both workflows below.

When exploring the codebase, read `GLOSSARY.md` (if it exists) so test names and interface vocabulary match the project's domain language, and respect ADRs in the area you're touching.

## What a good test is

Tests verify behavior through public interfaces, not implementation details. Code can change entirely; tests shouldn't. A good test reads like a specification: "user can checkout with valid cart" tells you exactly what capability exists, and it survives refactors because it doesn't care about internal structure.

See [tests.md](tests.md) for examples and [mocking.md](mocking.md) for mocking guidelines.

## Seams: where tests go

A **seam** is the public boundary you test at: the interface where you observe behavior without reaching inside. Tests live at seams, never against internals.

**Test only at pre-agreed seams.** Before writing any test, write down the seams under test and confirm them with the user. No test is written at an unconfirmed seam. You can't test everything, so agreeing the seams up front is how testing effort lands on the critical paths and complex logic instead of every edge case.

Ask: "What's the public interface, and which seams should we test?" Give each proposed seam a one-line note on what it catches and what it misses.

When the shape of that interface is itself in question (how deep the module is, where the seam belongs, what the interface should expose), call the Skill tool with "codebase-design" for the vocabulary (with no Skill tool, open the codebase-design skill's SKILL.md yourself). It is the shared source of the module, interface, depth, seam, adapter, leverage and locality terms, and it is a reference to consult, not a session to run.

## Anti-patterns

- **Implementation-coupled**: mocks internal collaborators, tests private methods, or verifies through a side channel (querying the database instead of using the interface). The tell: the test breaks when you refactor but behavior hasn't changed.
- **Tautological**: the expected value is derived the way the code derives it (calling the same helper, copying its formula, a snapshot taken from the code's own output and never checked), so the test shares the code's assumptions. When those assumptions are wrong (rounding, a missing discount, the wrong unit), test and code agree and the bug passes. Expected values must come from an independent source of truth: a known-good literal, a worked example, the spec.
- **Mock drift**: a boundary mock returns, raises or writes something the real dependency never would, so the test passes against behaviour that doesn't exist. Take the mock's behaviour from an independent source of truth too: a recorded response, the dependency's docs or types, a contract test.
- **Horizontal slicing**: writing all tests first, then all implementation. Bulk tests verify _imagined_ behavior: you test the _shape_ of things rather than user-facing behavior, the tests go insensitive to real changes, and you commit to test structure before understanding the implementation. Work in **vertical slices** instead: one test → one implementation → repeat, each test a **tracer bullet** that responds to what the last cycle taught you.

## Test-first features and bug fixes

- **Red.** Write one test for the next behavior and run it against the unchanged implementation. Before editing production code, verify that the test fails because the behavior is missing or incorrect. Fix test or setup errors and rerun. If the test passes unexpectedly, check whether it exercises the intended case and whether that behavior already works.
- **Green.** Make the smallest production change that addresses the failure. Rerun the same test and confirm it passes. Repeat one seam and one behavior at a time.
- **Refactoring is not part of the loop.** It belongs to the review stage (see the `code-review` skill), not the red → green implementation cycle.

## Integration coverage for existing behavior

Write and run the test against the current implementation. A passing first run is expected. If it's unclear whether the test catches the intended regression, try it against a known-bad implementation in an isolated fixture.

If the test fails, check the setup and expected behavior. If it exposes a bug and the task is coverage-only, report the failure and leave production code intact.
