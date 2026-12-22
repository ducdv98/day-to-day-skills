---
name: setup-d2d-skills
description: Configure this repo for the skills (local issue tracker, triage labels, domain doc layout). Run once per repo.
disable-model-invocation: true
---

# Setup D2D Skills

Scaffold the per-repo configuration the other skills assume:

- **Issue tracker**: where specs and tickets live. Always local markdown under `.scratch/`.
- **Triage labels**: the strings used for the triage roles.
- **Domain docs**: where `GLOSSARY.md` and ADRs live, and the rules for reading them.

Explore, present what you found, confirm with the user, then write.

## Process

### 1. Explore

Read whatever exists; assume nothing:

- `CLAUDE.md` and `AGENTS.md` at the repo root: which exists, and does either already have an `## Agent skills` section?
- `GLOSSARY.md` and `GLOSSARY-MAP.md` at the repo root, and the legacy `CONTEXT.md` / `CONTEXT-MAP.md`. If a legacy file is a glossary of domain terms (not an agent context file), offer to `git mv` it to its `GLOSSARY` name.
- `docs/adr/` and any `src/*/docs/adr/` directories.
- `docs/agents/`: this skill's prior output.
- `.scratch/`: specs and tickets already written, and whether git already tracks any of them.
- `.gitignore`: does it already list `.scratch/`?
- [Bounded contexts](https://martinfowler.com/bliki/BoundedContext.html), in the DDD sense. Almost every repo has one.

### 2. Present findings and ask

Summarise what's present and what's missing, then take the sections in order: one section, one answer, then the next. Lead each with the recommended answer so the user can accept it in a word.

**Section A: Issue tracker.** Tell the user specs and tickets will live as local markdown under `.scratch/`, per [issue-tracker-local.md](./issue-tracker-local.md). Then ask exactly one question:

> Track `.scratch/` in git? (recommended: **yes**, so specs and tickets are versioned and shared with the repo)

On **no**, `.scratch/` is listed in `.gitignore` and stays on this machine only.

**Section B: Triage labels.** Ask exactly one question:

> Keep the default triage labels? (recommended: **yes**)

The defaults are each role's name used as its label. Only on **no** (usually because the repo already uses other strings), collect the overrides.

**Section C: Domain docs.** Default to **single-context** (one `GLOSSARY.md` + `docs/adr/` at the repo root) and write it without asking. Offer **multi-context** (a root `GLOSSARY-MAP.md` pointing at per-context `GLOSSARY.md` files) only when exploration found several bounded contexts, then confirm the layout.

### 3. Confirm

Show the user a draft of:

- The `## Agent skills` block for `CLAUDE.md` / `AGENTS.md` (selection rules in step 4).
- `docs/agents/issue-tracker.md`, `docs/agents/triage-labels.md`, and `docs/agents/domain.md`.
- The `.gitignore` change, if Section A's answer requires one.

Let them edit before writing.

### 4. Write

**Pick the file to edit:**

- If `CLAUDE.md` exists, edit it.
- Else if `AGENTS.md` exists, edit it.
- If neither exists, ask the user which to create.

Edit only the file that already exists; never create the other one beside it. If an `## Agent skills` block exists, update it in place and leave the surrounding sections untouched.

The block:

```markdown
## Agent skills

### Issue tracker

Specs and tickets live as local markdown under `.scratch/`. See `docs/agents/issue-tracker.md`.

### Triage labels

[one-line summary of the label vocabulary]. See `docs/agents/triage-labels.md`.

### Domain docs

[one-line summary of layout: "single-context" or "multi-context"]. See `docs/agents/domain.md`.
```

Then write the docs files from the seed templates in this folder:

- [issue-tracker-local.md](./issue-tracker-local.md) → `docs/agents/issue-tracker.md`, with the tracked flag set from Section A
- [triage-labels.md](./triage-labels.md) → `docs/agents/triage-labels.md`, with any overrides from Section B
- [domain.md](./domain.md) → `docs/agents/domain.md`, with the layout from Section C

Then make `.gitignore` match Section A:

- **Tracked:** if `.gitignore` lists `.scratch/`, remove that line.
- **Untracked:** add `.scratch/` to `.gitignore`, creating the file if needed. If git already tracks files under `.scratch/`, ignoring the folder won't untrack them: tell the user, and run `git rm -r --cached .scratch` only if they agree (it keeps the files on disk).

### 5. Done

Tell the user setup is complete. They can edit `docs/agents/*.md` directly later; re-run this skill only to start from scratch.
