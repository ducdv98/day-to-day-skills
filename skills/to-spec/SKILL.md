---
name: to-spec
description: Turn the current conversation into a written spec, with no interview.
disable-model-invocation: true
---

# To Spec

Synthesize what is already known into a spec. Do NOT interview the user. If a gap blocks the spec, list it under Further Notes instead of stalling, or point the user to `ask-and-answer`.

Read `docs/agents/issue-tracker.md` and `docs/agents/triage-labels.md` before you start. If either file is missing, stop and tell the user to run `/setup-d2d-skills`.

## Process

1. **Explore the repo** if you haven't already. Use the project's domain glossary vocabulary throughout. Respect ADRs in the area you're touching.

2. **Sketch the test seams.** Prefer existing seams to new ones, and use the highest seam possible. If a new seam is needed, propose it at the highest point you can. The fewer seams, the better; one is ideal. Check with the user that these seams match their expectations before writing.

3. **Write the spec** with the template below, then publish it to the issue tracker. Apply the `ready-for-agent` triage label; no need for additional triage.

## Template

<spec-template>

```md
# <Feature name>

## Problem Statement

The problem the user is facing, from the user's perspective.

## Solution

The solution, from the user's perspective.

## User Stories

A long, numbered, extensive list covering every aspect of the feature. Format:

1. As an <actor>, I want <feature>, so that <benefit>

## Implementation Decisions

- Modules built or modified, and their interfaces
- Technical clarifications from the user
- Architectural decisions, schema changes, API contracts
- Specific interactions

No file paths or code snippets: they go stale fast. Exception: a prototype snippet that encodes a decision more precisely than prose (state machine, reducer, schema, type shape). Inline only the decision-rich part and note it came from a prototype.

## Testing Decisions

- What makes a good test: external behavior only, not implementation details
- Which modules will be tested, and at which seam
- Prior art: similar tests already in the codebase

## Out of Scope

Things this spec deliberately does not cover.

## Further Notes

Open questions, risks, anything else.
```

</spec-template>

## Rules

- Spec content is the *what* and *why*, not a task list. Slicing into tickets is a separate step.
- Never restate glossary definitions; use the terms.
- Link ADRs that constrain the design rather than copying them.
