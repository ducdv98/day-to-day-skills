---
name: prototype
description: Build a throwaway prototype to answer a design question. Use when the user wants to sanity-check whether a state model or logic feels right, or explore what a UI should look like.
---

# Prototype

A prototype is **throwaway code that answers a question**. The question decides the shape.

## Pick a branch

Identify which question is being answered, using the user's prompt, the surrounding code, or by asking if the user is around:

- **"Does this logic / state model feel right?"** → read [LOGIC.md](LOGIC.md).
- **"What should this look like?"** → read [UI.md](UI.md).

The two branches produce very different artifacts, so getting this wrong wastes the whole prototype. If the question is genuinely ambiguous and the user isn't reachable, default to whichever branch better matches the surrounding code (a backend module → logic; a page or component → UI) and state the assumption at the top of the prototype.

## Rules that apply to both

1. **Throwaway from day one, and clearly marked as such.** Locate the prototype code close to where it will actually be used (next to the module or page it's prototyping for) so context is obvious, but name it so a casual reader can see it's a prototype, not production. For throwaway UI routes, obey whatever routing convention the project already uses; don't invent a new top-level structure.
2. **Trivial to run.** A UI prototype starts from one command in the project's task runner: `pnpm <name>`, `python <path>`, `bun <path>`, etc. A logic demo is a single HTML file the user double-clicks, or a one-command script when the real runtime decides the answer (see [LOGIC.md](LOGIC.md)). Either way, no thinking required to start it.
3. **No persistence by default.** State lives in memory. Persistence is the thing the prototype is _checking_, not something it should depend on. If the question explicitly involves a database, hit a scratch DB or a local file with a clear "PROTOTYPE, wipe me" name.
4. **Skip the polish.** No tests, no error handling beyond what makes the prototype _runnable_, no abstractions. The point is to learn something fast.
5. **Surface the state.** After every action (logic) or on every variant switch (UI), print or render the full relevant state so the user can see what changed.
6. **Capture it when done.** See below.

## Capture it when done

The prototype is a **primary source**: keep it on a throwaway branch, and keep only the validated decision on the working branch. In this order:

1. **Commit the prototype to a throwaway branch.** Record the starting commit (`git rev-parse HEAD`) and branch (`git branch --show-current`, empty on a detached HEAD, which is normal in agent-managed worktrees). Then `git switch -c prototype/<slug>`, `git add` the prototype's files by path (never `git add -A` or `git add .`), `git commit -- <those paths>`, then return: `git switch <branch>`, or `git switch --detach <starting commit>` if there was no branch. Never merge the branch, and push it only if the user asks. If a file you changed for the prototype also holds uncommitted user changes, stop and ask before committing.
2. **Record the answer**: the question, the verdict and why, and the branch name. If a ticket or spec prompted the prototype, append this under `## Comments` in its file, following the repo's issue tracker doc. If there is none yet, state it in the conversation so it can go into the spec.
3. **Fold in the decision** only if the user has asked for the implementation. Otherwise stop at the recorded answer: the decision belongs in the spec or ticket, and the code comes later.
