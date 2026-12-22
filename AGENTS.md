# day-to-day-skills

Personal agent skills, one folder per skill under `skills/`, each with a `SKILL.md` and an `agents/openai.yaml`.

Every `SKILL.md` is either user-invoked (`disable-model-invocation: true` plus `policy.allow_implicit_invocation: false` in `agents/openai.yaml`, reachable only by the human) or model-invoked (model- or user-reachable). See [.agents/invocation.md](./.agents/invocation.md) before adding a skill, changing its invocation, or making one skill call another.

When you add, rename, or remove a skill, update the skill list and the tree in `README.md`.
