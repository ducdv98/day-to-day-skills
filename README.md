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

**Set up each repo**

Installed skills carry the plugin's prefix. Run the setup skill once in each repo you work in:

- **Claude Code:** type `/d2d-skills:setup-d2d-skills`.
- **Codex:** open `/skills` or type `$`, then select `d2d-skills:setup-d2d-skills`.

Every other skill is started the same way, e.g. `d2d-skills:implement`.

## Workflow

[![Workflow diagram: an idea goes through an interview, a spec and tickets to implement, with research for open facts and a prototype for open design questions; an incoming issue goes through triage; a hard bug goes to debugging; code that is hard to change goes through an architecture review to a spec](./docs/workflow.jpg)](./docs/workflow.jpg)

Blue skills start only when you type their name; the agent can start green ones too. Solid arrows are the usual next step, and dotted arrows are one skill calling another.

First, run `setup-d2d-skills` once per repo: `to-spec`, `to-tickets` and `triage` stop without the config it writes. Then start from what you have:

- **A new idea or plan**
  1. `idea` interviews you and writes the glossary and ADRs as decisions settle. Use `qa-me` for the interview alone.
  2. `to-spec` turns that conversation into a spec.
  3. `to-tickets` splits the spec into vertical slices, each listing what blocks it. For small work, skip this and give the spec straight to `implement`.
  4. `implement` builds each ticket with `tdd`, commits, reviews its own commits with `code-review`, commits any fixes, and marks the ticket done.
- **An incoming issue:** `triage` checks the claim, interviews you if the request is vague, and labels the issue. Once it is `ready-for-agent`, pass it to `implement`. The other outcomes (`needs-info`, `ready-for-human`, `wontfix`) are not in the diagram.
- **A hard bug or slowdown:** `debugging` builds a command that fails on the bug, finds the cause, fixes it, and calls `tdd` for the regression test.
- **Code that is getting hard to change:** `improve-codebase-architecture` finds modules worth deepening, shows them in an HTML report, and interviews you on the one you pick. Then type `to-spec`, or `implement` for a small refactor.
- **A fact you need from outside the repo:** `research` sends a background agent to the primary sources and leaves a cited Markdown file. Use it during `idea` or `qa-me`, or any time a decision is waiting on how something really works. Quick lookups are answered in the conversation, with no file.
- **A design question talking won't settle:** `prototype` builds something throwaway you can click through. Use it during `idea`, or whenever a ticket raises the question, then carry the answer into the spec or ticket.
- **Work that has to move:** `handoff` writes a document a fresh session can pick up from. Use it to switch between Claude Code and Codex, move to another directory, pass work to someone else, or split off a side task. To carry on in the same place, compacting the conversation is usually enough.

No skill can start a blue one, so you type each of those steps yourself.

To change the diagram, edit [docs/workflow.tldraw](./docs/workflow.tldraw) in the tldraw desktop app, then export it over `docs/workflow.jpg`.

## Skills

**Model-invoked** (the agent can fire them from their description; you can also type them)

- **[ask-and-answer](./skills/ask-and-answer/SKILL.md)**: Interview me about a plan or decision in rounds of numbered questions, each with a recommended answer and reasoning, until every branch is resolved.
- **[domain-modeling](./skills/domain-modeling/SKILL.md)**: Build and sharpen a project's domain model: challenge terms, test them with scenarios, and write `GLOSSARY.md` and ADRs as decisions settle. The format rules live in side files (`GLOSSARY-FORMAT.md`, `ADR-FORMAT.md`) that load only when needed.
- **[codebase-design](./skills/codebase-design/SKILL.md)**: Shared vocabulary for designing deep modules (module, interface, depth, seam, adapter, leverage, locality). Side files cover deepening a cluster given its dependencies (`DEEPENING.md`) and exploring alternative interfaces with parallel sub-agents (`DESIGN-IT-TWICE.md`).
- **[tdd](./skills/tdd/SKILL.md)**: Test-driven development in red → green slices and integration coverage for existing behavior, both at agreed public seams. Covers what a good test is, the anti-patterns (implementation-coupled, tautological, mock drift, horizontal slicing), and side files for test examples (`tests.md`) and when to mock (`mocking.md`). Calls `codebase-design` when the interface shape is in question.
- **[code-review](./skills/code-review/SKILL.md)**: Review the changes since a fixed point (commit, branch, tag, merge-base) on two separate axes: Standards (documented repo standards plus a baseline of Fowler code smells) and Spec (does it match the originating issue or spec). Runs each axis in its own sub-agent and reports them side by side, never merged.
- **[debugging](./skills/debugging/SKILL.md)**: Diagnosis loop for hard bugs and performance regressions: build one fast command that goes red on this bug, then minimise, hypothesise, instrument, fix, and clean up. Calls `tdd` for the regression test. Includes a script template (`scripts/hitl-loop.template.sh`) for bugs only a human can reproduce.
- **[prototype](./skills/prototype/SKILL.md)**: Build a throwaway prototype to answer a design question: one shareable HTML file for logic and state models, or a one-command script when the real runtime decides the answer (`LOGIC.md`), or several radically different UI variants on one route (`UI.md`). Keeps the prototype on a local `prototype/<slug>` branch and records the answer in the ticket or spec.
- **[research](./skills/research/SKILL.md)**: Answer one narrow question from primary sources (official docs, source code, specs, first-party APIs) in a background agent, and save the findings as a Markdown file with a source for each claim and a list of what couldn't be verified. Goes under `.scratch/` unless the repo already has a place for such notes.

**User-invoked** (only I can fire them, by typing the name)

- **[setup-d2d-skills](./skills/setup-d2d-skills/SKILL.md)**: Run once per repo. Writes `docs/agents/` config (local issue tracker under `.scratch/`, triage labels, domain doc rules) and points `AGENTS.md` at it, with `CLAUDE.md` importing `AGENTS.md` so Claude Code and Codex read the same guidance. Ported from `setup-matt-pocock-skills`, local tracker only.
- **[to-spec](./skills/to-spec/SKILL.md)**: Synthesize the conversation and codebase into a spec (problem, solution, user stories, implementation and testing decisions) published to the issue tracker with the `ready-for-agent` triage label. No interview.
- **[to-tickets](./skills/to-tickets/SKILL.md)**: Break a spec, plan, or conversation into tracer-bullet tickets (vertical slices), each declaring what blocks it, and publish them to the issue tracker as one `.scratch/<feature>/issues/<NN>-<slug>.md` file per ticket. Quizzes me on the breakdown first.
- **[implement](./skills/implement/SKILL.md)**: Build the work in a spec or tickets: fetch the ticket from the issue tracker, work test-first with `tdd` at agreed seams, run typechecks and tests as it goes, commit to the current branch, then review its own commits with `code-review` and commit any fixes.
- **[triage](./skills/triage/SKILL.md)**: Ported from mattpocock/skills, local tracker only. Moves issues through the triage roles (`bug`, `enhancement`, `needs-triage`, `needs-info`, `ready-for-agent`, `ready-for-human`, `wontfix`) and writes agent briefs.
- **[qa-me](./skills/qa-me/SKILL.md)**: A one-line wrapper that calls `ask-and-answer`.
- **[idea](./skills/idea/SKILL.md)**: A wrapper that calls `ask-and-answer` and `domain-modeling`, so the interview writes the glossary and ADRs as it goes.
- **[handoff](./skills/handoff/SKILL.md)**: Compact the conversation into one document for another session or agent: goal, git state, decisions and why, open questions, what is unverified, and which skills to use next. Points at specs, tickets and commits instead of copying them, redacts secrets, and saves to the OS temp directory unless I name another place. For another person or machine, it uses paths that work there and lists what to send along.
- **[improve-codebase-architecture](./skills/improve-codebase-architecture/SKILL.md)**: Scan the codebase, hot spots first, for shallow modules worth deepening. Shows the candidates as before/after diagrams in one offline HTML file in the OS temp directory (`HTML-REPORT.md` has the format), then interviews me on the one I pick with `ask-and-answer` and `domain-modeling`. Changes no production code.

## How it is built

- One folder per skill under `skills/`, each with a `SKILL.md`. In Claude Code, a model-invoked skill's `name` and `description` are always in context. Codex CLI 0.176.0 and later list only the name by default; to include descriptions, set `omit_skill_descriptions = false` under `[features]` in `~/.codex/config.toml`. In both, the body loads when the skill fires.
- `agents/openai.yaml` beside each `SKILL.md` holds Codex metadata.
- `.claude-plugin/` holds the plugin and marketplace manifests. Codex reads the same files, so there is no separate Codex manifest. Both tools find every folder under `skills/` on their own, and there is deliberately no `version`: each pushed commit is an update.
- Model-invoked vs user-invoked, and how one skill calls another: see [.agents/invocation.md](./.agents/invocation.md).

[![Skill folders grouped by who can start them, each listing the files it has besides SKILL.md and agents/openai.yaml](./docs/skills.jpg)](./docs/skills.jpg)

To change this diagram, edit [docs/skills.tldraw](./docs/skills.tldraw) the same way and export it over `docs/skills.jpg`.

## Adding a skill

1. Create `skills/<name>/SKILL.md` with `---` on the very first line.
2. Make `name:` match the folder name.
3. Choose the invocation: model-invoked (trigger-rich description) or user-invoked (`disable-model-invocation: true`).
4. Add `agents/openai.yaml`, with the `policy` block for user-invoked skills.
5. Run `claude plugin validate .` and check the skill is listed. The missing-version, `CLAUDE.md` and missing-icon warnings are expected. Don't use skill-creator's `quick_validate.py` for user-invoked skills: it rejects `disable-model-invocation`, which Claude Code needs to keep them user-only.
6. Install or update the plugin, restart, and test on more than one model.
