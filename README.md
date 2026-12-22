# day-to-day-skills

My personal agent skills for daily work, for Claude Code and Codex. Inspired by [mattpocock/skills](https://github.com/mattpocock/skills) with customizations for my own workflow.

## Install

The repo is a plugin (`d2d-skills`) and its own marketplace (`ducdv98`).

**Claude Code**

```bash
claude plugin marketplace add ducdv98/day-to-day-skills
claude plugin install d2d-skills@ducdv98
```

Update, then restart Claude Code:

```bash
claude plugin marketplace update ducdv98
claude plugin update d2d-skills@ducdv98
```

**Codex**

```bash
codex plugin marketplace add ducdv98/day-to-day-skills
codex plugin add d2d-skills@ducdv98
```

Update, then start a new session:

```bash
codex plugin marketplace upgrade ducdv98
```

Installed skills carry the plugin's prefix, e.g. `d2d-skills:implement`. Then run `setup-d2d-skills` once in each repo you work in.

## Skills

**Model-invoked** (the agent can fire them from their description; you can also type them)

- **[ask-and-answer](./skills/ask-and-answer/SKILL.md)**: Interview me about a plan or decision in rounds of numbered questions, each with a recommended answer and reasoning, until every branch is resolved.
- **[domain-modeling](./skills/domain-modeling/SKILL.md)**: Build and sharpen a project's domain model: challenge terms, test them with scenarios, and write `GLOSSARY.md` and ADRs as decisions settle. The format rules live in side files (`GLOSSARY-FORMAT.md`, `ADR-FORMAT.md`) that load only when needed.
- **[codebase-design](./skills/codebase-design/SKILL.md)**: Shared vocabulary for designing deep modules (module, interface, depth, seam, adapter, leverage, locality). Side files cover deepening a cluster given its dependencies (`DEEPENING.md`) and exploring alternative interfaces with parallel sub-agents (`DESIGN-IT-TWICE.md`).
- **[tdd](./skills/tdd/SKILL.md)**: Test-driven development in red → green slices and integration coverage for existing behavior, both at agreed public seams. Covers what a good test is, the anti-patterns (implementation-coupled, tautological, mock drift, horizontal slicing), and side files for test examples (`tests.md`) and when to mock (`mocking.md`). Calls `codebase-design` when the interface shape is in question.
- **[code-review](./skills/code-review/SKILL.md)**: Review the changes since a fixed point (commit, branch, tag, merge-base) on two separate axes: Standards (documented repo standards plus a baseline of Fowler code smells) and Spec (does it match the originating issue or spec). Runs each axis in its own sub-agent and reports them side by side, never merged.
- **[debugging](./skills/debugging/SKILL.md)**: Diagnosis loop for hard bugs and performance regressions: build one fast command that goes red on this bug, then minimise, hypothesise, instrument, fix, and clean up. Calls `tdd` for the regression test. Includes a script template (`scripts/hitl-loop.template.sh`) for bugs only a human can reproduce.

**User-invoked** (only I can fire them, by typing the name)

- **[setup-d2d-skills](./skills/setup-d2d-skills/SKILL.md)**: Run once per repo. Writes `docs/agents/` config (local issue tracker under `.scratch/`, triage labels, domain doc rules) and points `CLAUDE.md` / `AGENTS.md` at it. Ported from `setup-matt-pocock-skills`, local tracker only.
- **[to-spec](./skills/to-spec/SKILL.md)**: Synthesize the conversation and codebase into a spec (problem, solution, user stories, implementation and testing decisions) published to the issue tracker with the `ready-for-agent` triage label. No interview.
- **[to-tickets](./skills/to-tickets/SKILL.md)**: Break a spec, plan, or conversation into tracer-bullet tickets (vertical slices), each declaring what blocks it, and publish them to the issue tracker as one `.scratch/<feature>/issues/<NN>-<slug>.md` file per ticket. Quizzes me on the breakdown first.
- **[implement](./skills/implement/SKILL.md)**: Build the work in a spec or tickets: fetch the ticket from the issue tracker, work test-first with `tdd` at agreed seams, run typechecks and tests as it goes, commit to the current branch, then review its own commits with `code-review` and commit any fixes.
- **[triage](./skills/triage/SKILL.md)**: Ported from mattpocock/skills, local tracker only. Moves issues through the triage roles (`bug`, `enhancement`, `needs-triage`, `needs-info`, `ready-for-agent`, `ready-for-human`, `wontfix`) and writes agent briefs.
- **[qa-me](./skills/qa-me/SKILL.md)**: A one-line wrapper that calls `ask-and-answer`.
- **[idea](./skills/idea/SKILL.md)**: A wrapper that calls `ask-and-answer` and `domain-modeling`, so the interview writes the glossary and ADRs as it goes.

## How it is built

- One folder per skill under `skills/`, each with a `SKILL.md`. A model-invoked skill's frontmatter (`name`, `description`) is always in context; the body loads when the skill fires.
- `agents/openai.yaml` beside each `SKILL.md` holds Codex metadata.
- `.claude-plugin/` holds the plugin and marketplace manifests. Codex reads the same files, so there is no separate Codex manifest. Both tools find every folder under `skills/` on their own, and there is deliberately no `version`: each pushed commit is an update.
- Model-invoked vs user-invoked, and how one skill calls another: see [.agents/invocation.md](./.agents/invocation.md).

```
skills/
  ask-and-answer/
    SKILL.md
    agents/openai.yaml
  domain-modeling/
    SKILL.md
    GLOSSARY-FORMAT.md
    ADR-FORMAT.md
    agents/openai.yaml
  codebase-design/
    SKILL.md
    DEEPENING.md
    DESIGN-IT-TWICE.md
    agents/openai.yaml
  tdd/
    SKILL.md
    tests.md
    mocking.md
    agents/openai.yaml
  code-review/
    SKILL.md
    agents/openai.yaml
  debugging/
    SKILL.md
    scripts/hitl-loop.template.sh
    agents/openai.yaml
  idea/
    SKILL.md
    agents/openai.yaml
  triage/
    SKILL.md
    AGENT-BRIEF.md
    OUT-OF-SCOPE.md
    agents/openai.yaml
  to-spec/
    SKILL.md
    agents/openai.yaml
  to-tickets/
    SKILL.md
    agents/openai.yaml
  implement/
    SKILL.md
    agents/openai.yaml
  qa-me/
    SKILL.md
    agents/openai.yaml
  setup-d2d-skills/
    SKILL.md
    issue-tracker-local.md
    triage-labels.md
    domain.md
    agents/openai.yaml
```

## Adding a skill

1. Create `skills/<name>/SKILL.md` with `---` on the very first line.
2. Make `name:` match the folder name.
3. Choose the invocation: model-invoked (trigger-rich description) or user-invoked (`disable-model-invocation: true`).
4. Add `agents/openai.yaml`, with the `policy` block for user-invoked skills.
5. Run `claude plugin validate .` and check the skill is listed. The missing-version and `CLAUDE.md` warnings are expected.
6. Install or update the plugin, restart, and test on more than one model.
