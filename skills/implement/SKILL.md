---
name: implement
description: "Implement a piece of work based on a spec or set of tickets."
disable-model-invocation: true
---

Implement the work described by the user in the spec or tickets.

If the user passes a ticket reference, fetch it (and its spec, if any) from the issue tracker and state its title before starting. If the reference is ambiguous, ask.

Before starting a ticket, read its **Blocked by** line. If any ticket it lists isn't `done` (per the tracker doc), name the unfinished ones and ask before starting. Given several tickets, work them in dependency order: a ticket only once all its blockers are done, whether they were done before you started or in this session.

Before editing anything, record the current `HEAD` SHA and the output of `git status`. The SHA is the baseline for the review; the status is the record of changes the user already had.

Call the Skill tool with "tdd" where possible, at pre-agreed seams (with no Skill tool, open the tdd skill's SKILL.md yourself).

Run typechecking regularly, single test files regularly, and the full test suite after the last code change, before committing it. If review fixes change code, that makes them the last change: run the full suite again before committing them.

Once done, commit your work to the current branch. Commit only the files you changed: `git add` them by path (never `git add -A` or `git add .`), then `git commit -- <those paths>`, so anything the user had already staged stays out. If a file you changed also had uncommitted user changes in the recorded status, stop and ask how to handle it before committing.

For every commit message here, including the fixes below, follow the pattern of the repo's existing commit messages (`git log -20`). If there's no clear pattern, use Conventional Commits 1.0.0 (https://www.conventionalcommits.org/en/v1.0.0/):

- Format: `<type>[optional scope]: <description>`, then an optional body and optional footers, each separated by a blank line.
- Types: `feat` (a new feature) and `fix` (a bug fix) are defined by the spec. Use these others where they fit: `build`, `chore`, `ci`, `docs`, `style`, `refactor`, `perf`, `test`.
- Breaking change: add `!` before the colon (`feat(api)!: ...`), or a `BREAKING CHANGE: <description>` footer.

Then call the Skill tool with "code-review" (with no Skill tool, open the code-review skill's SKILL.md yourself) to review all commits made in this session. Give it the recorded starting SHA as the fixed point, `HEAD` as the target, committed work (not work in progress), and the ticket or spec you implemented as the spec. Commit any fixes on top, the same way.

Then mark each ticket you implemented done, following the tracker doc. Mark nothing done for a spec without tickets.
