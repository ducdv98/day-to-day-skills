---
name: improve-codebase-architecture
description: Scan a codebase for modules worth deepening, show them as a visual HTML report, then interview me on the one I pick.
argument-hint: "Which module or area? Leave empty to scan the hot spots"
disable-model-invocation: true
---

# Improve Codebase Architecture

Surface architectural friction and propose **deepening opportunities**: refactors that turn shallow modules into deep ones. The aim is code that is easier to test and easier for an agent to navigate.

This is a survey and a design conversation. Don't change production code here.

First, call the Skill tool with "codebase-design" (with no Skill tool, open the codebase-design skill's SKILL.md yourself). It owns the vocabulary (**module**, **interface**, **depth**, **seam**, **adapter**, **leverage**, **locality**) and the principles, such as the deletion test. Use its terms exactly in every suggestion.

## 1. Explore

**Decide where to look first.** Deepening pays off when it makes future changes easier, so favour code that keeps changing:

- If the user named a module, subsystem or pain point, look there.
- Otherwise, find the hot spots: the files and areas that come up most in the recent history (`git log --since="6 months ago" --name-only --format=`, reaching further back in a quiet repo). Ignore lockfiles, generated files and docs. If changes are scattered, or there is little history, widen the net.

Read `GLOSSARY.md` (through `GLOSSARY-MAP.md` if there is one) and the ADRs in `docs/adr/` that touch the area. The glossary gives names to good seams; the ADRs record decisions not to reopen lightly. If neither exists, carry on.

Then start a sub-agent with a fresh context window to walk that code. It can't see this conversation, so give it the paths, the relevant glossary terms and ADRs, the codebase-design vocabulary, and the questions below. Ask for file paths and line numbers as evidence. If you can't spawn sub-agents, do the walk yourself.

Explore organically rather than by checklist, noting where there is friction:

- Where does understanding one concept mean bouncing between many small modules?
- Where is a module **shallow**, its interface nearly as complex as its implementation?
- Where were pure functions extracted just for testability, while the real bugs hide in how they're called (no **locality**)?
- Where do tightly coupled modules leak across their seams?
- What is untested, or hard to test through its current interface?

Two separate checks turn friction into a candidate:

- **Is this module a pass-through?** Apply codebase-design's **deletion test** to anything that looks shallow. If its complexity would vanish, it's a candidate to fold into a deeper module. If the complexity would reappear across its callers, it's earning its keep: leave it.
- **Is a module missing?** Look for knowledge that several callers each have to get right themselves: the order of calls, a shared rule, error handling. Giving it one home is a candidate even when every existing module passes the deletion test.

Before a candidate goes in the report, open the files it rests on and confirm the friction is really there. Drop any that don't hold up. If none do, say so and stop: a short list, or an empty one, is a valid result.

## 2. Report

Write one self-contained HTML file, following [HTML-REPORT.md](HTML-REPORT.md), to `architecture-review-<repo>-<YYYYMMDD-HHMMSS>.html` in the OS temp directory (`$TMPDIR`, else `/tmp`; `%TEMP%` on Windows), so nothing lands in the repo. Never overwrite an existing file: if the name is taken, add a suffix. If you can't write the file, present the candidates in the conversation.

**Check the rendered page before handing it over.** If a browser is available, headless included, render the report and look at every diagram for clipped or overflowing text and for arrows crossing boxes or labels. Fix what you find and render again. If you can't render it, tell the user the diagrams weren't checked.

Then open the report for the user and give them its complete absolute path.

Name things with `GLOSSARY.md` for the domain and codebase-design for the architecture: "the Order intake module", not "the FooBarHandler" or "the Order service".

**ADR conflicts:** include a candidate that contradicts an ADR only when the friction is real enough to reopen it, and mark that on its card. Don't list every refactor an ADR forbids.

Don't propose interfaces yet. In the conversation, list the candidates by name with their strength, then ask which one to explore, and wait.

## 3. Work through the chosen one

Once the user picks, call the Skill tool twice, for "ask-and-answer" and "domain-modeling"; with no Skill tool, open each skill's SKILL.md yourself. Interview the user on the constraints, the dependencies, the shape of the deepened module, what sits behind the seam, and which tests survive.

**The user chooses the interface.** Once the constraints are settled, ask about it as its own question, even if one design looks obvious. Show your recommended interface (its entry points and a short usage example) beside at least one real alternative, with the trade-off between them. Agreement on the constraints isn't agreement on the interface.

As decisions settle:

- **The module is named after a concept missing from `GLOSSARY.md`, or a fuzzy term gets sharpened:** update the glossary then and there, as domain-modeling describes.
- **The user wants to compare interfaces:** use codebase-design's design-it-twice pattern.
- **The user rejects the candidate for a lasting reason:** offer to record it as an ADR, so a later review doesn't suggest it again. Skip this for passing reasons ("not worth it right now") and obvious ones.

## 4. Next step

Start this only after the user has accepted an interface, or given their own, and confirmed the shared understanding. Until then, stay in step 3 and don't suggest a next skill.

Sum up the design in a few lines: the module, its interface, what moves behind the seam, and which tests change. Then name the skill for the user to type next, since you can't start it:

- `to-spec` when the refactor spans several commits or sessions.
- `implement` when it fits in one.

If other candidates are still worth doing, mention them by name. The report is in temp and may be cleaned up, so offer to save any the user wants to keep.
