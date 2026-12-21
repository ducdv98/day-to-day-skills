# day-to-day-skills

My personal agent skills for daily work, for Claude Code. Inspired by [mattpocock/skills](https://github.com/mattpocock/skills) with customizations for my own workflow.
## Skills

**Model-invoked** (the agent can fire them from their description; you can also type them)

- **[ask-and-answer](./skills/ask-and-answer/SKILL.md)**: Interview me about a plan or decision in rounds of numbered questions, each with a recommended answer and reasoning, until every branch is resolved.

**User-invoked** (only I can fire them, by typing the name)

- **[qa-me](./skills/qa-me/SKILL.md)**: A one-line wrapper that calls `ask-and-answer`.

## How it is built

- One folder per skill under `skills/`, each with a `SKILL.md`. The frontmatter (`name`, `description`) is always in context; the body loads when the skill fires.
- **Model-invoked skills** hold the real discipline. Their `description` carries the trigger phrases.
- **User-invoked skills** set `disable-model-invocation: true`, have a short human-facing description, and only forward to a model-invoked skill with "Call the Skill tool with ...". A user-invoked skill never calls another user-invoked one.
- `agents/openai.yaml` beside each `SKILL.md` holds Codex metadata. User-invoked skills add `policy.allow_implicit_invocation: false` to match `disable-model-invocation`.

```
skills/
  ask-and-answer/
    SKILL.md
    agents/openai.yaml
  qa-me/
    SKILL.md
    agents/openai.yaml
```

## Adding a skill

1. Create `skills/<name>/SKILL.md` with `---` on the very first line.
2. Make `name:` match the folder name.
3. Choose the invocation: model-invoked (trigger-rich description) or user-invoked (`disable-model-invocation: true`).
4. Add `agents/openai.yaml`, with the `policy` block for user-invoked skills.
5. Link it, restart, and test on more than one model.
