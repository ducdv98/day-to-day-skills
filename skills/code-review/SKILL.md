---
name: code-review
description: "Review the changes since a fixed point (commit, branch, tag, or merge-base) along two axes: Standards (does the code follow this repo's documented coding standards?) and Spec (does the code match what the originating issue/spec asked for?). Runs both reviews in parallel sub-agents and reports them side by side. Use when the user wants to review a branch, a PR, work-in-progress changes, or asks to \"review since X\"."
---

Two-axis review of the changes since a fixed point the user supplies:

- **Standards**: does the code conform to this repo's documented coding standards?
- **Spec**: does the code faithfully implement the originating issue / spec?

Both axes run as **parallel sub-agents** so they don't pollute each other's context, then this skill aggregates their findings. Start every sub-agent with a fresh context window.

## Process

### 1. Pin the fixed point and the target

Whatever the user said is the fixed point (a commit SHA, branch name, tag, `main`, `HEAD~5`, etc.). If they didn't specify one, ask for it.

The target is the code under review. It's `HEAD` unless the user names something else:

- **A branch**: the target is that branch. Review it by name; don't assume it's checked out.
- **A PR**: fetch its head (on GitHub, `git fetch origin pull/<N>/head`, then use `FETCH_HEAD`'s SHA as the target), and unless the user gave a fixed point, use the PR's base branch (`origin/<base>`).

Then choose the diff by what the user asked to review:

- **Committed work** (a branch, a PR, "since X"): `git diff <fixed-point>...<target>`. This is the target's commits since the merge base and leaves out every uncommitted local edit.
- **Work in progress** (the user asks for uncommitted, local or WIP changes): `git diff --merge-base <fixed-point>` plus the untracked files (`git ls-files --others --exclude-standard`). This reads the working tree, so the target must be `HEAD`.

If the target is `HEAD`, the request doesn't say which, and the working tree has uncommitted changes, ask whether to include them.

List the commits with `git log <fixed-point>..<target> --oneline`.

Before going further, confirm the fixed point and the target resolve (`git rev-parse <fixed-point> <target>`) and there is something to review. In committed-work mode that means the diff is non-empty; in work-in-progress mode, the tracked diff **or** the untracked list is non-empty: new files alone are a change worth reviewing. A bad ref or nothing to review should fail here, not inside two parallel sub-agents.

### 2. Identify the spec source

Look for the originating spec, in this order, and stop at the first one found:

1. A spec the user supplied: a path passed as an argument, an issue reference, or text in the request. It always wins over anything inferred below.
2. Issue references in the commit messages (`#123`, `Closes #45`, GitLab `!67`, etc.). Read the full messages (`git log <fixed-point>..<target> --format=%B`), not the one-line list: references like `Closes #45` usually sit in the body.
3. A spec file under `docs/`, `specs/`, or `.scratch/` matching the branch name or feature.
4. If nothing is found, ask the user where the spec is. If they say there isn't one, the **Spec** sub-agent will skip and report "no spec available".

Fetching an issue (from 1 or 2) follows the workflow in the tracker doc, which should have been provided to you. If it wasn't, tell the user to run `/setup-d2d-skills`. Nothing else in this skill needs the tracker.

### 3. Identify the standards sources

Search the repo for every file that documents how code should be written. When `CODING_STANDARDS.md` or `CONTRIBUTING.md` exists, it must be on the list.

On top of whatever the repo documents, the Standards axis always carries the **smell baseline** below: a fixed set of Fowler code smells (_Refactoring_, ch.3) that applies even when a repo documents nothing. Two rules bind it:

- **The repo overrides.** A documented repo standard always wins; where it endorses something the baseline would flag, suppress the smell.
- **Always a judgement call.** Each smell is a labelled heuristic ("possible Feature Envy"), never a hard violation. Like any standard here, skip anything tooling already enforces.

Each smell reads *what it is* → *how to fix*; match it against the diff:

- **Mysterious Name**: a function, variable, or type whose name doesn't reveal what it does or holds. → rename it; if no honest name comes, the design's murky.
- **Duplicated Code**: the same logic shape appears in more than one hunk or file in the change. → extract the shared shape, call it from both.
- **Feature Envy**: a method that reaches into another object's data more than its own. → move the method onto the data it envies.
- **Data Clumps**: the same few fields or params keep travelling together (a type wanting to be born). → bundle them into one type, pass that.
- **Primitive Obsession**: a primitive or string standing in for a domain concept that deserves its own type. → give the concept its own small type.
- **Repeated Switches**: the same `switch`/`if`-cascade on the same type recurs across the change. → replace with polymorphism, or one map both sites share.
- **Shotgun Surgery**: one logical change forces scattered edits across many files in the diff. → gather what changes together into one module.
- **Divergent Change**: one file or module is edited for several unrelated reasons. → split so each module changes for one reason.
- **Speculative Generality**: abstraction, parameters, or hooks added for needs the spec doesn't have. → delete it; inline back until a real need shows.
- **Message Chains**: long `a.b().c().d()` navigation the caller shouldn't depend on. → hide the walk behind one method on the first object.
- **Middle Man**: a class or function that mostly just delegates onward. → cut it, call the real target direct.
- **Refused Bequest**: a subclass or implementer that ignores or overrides most of what it inherits. → drop the inheritance, use composition.

### 4. Spawn both sub-agents in parallel

Issue both sub-agent calls together, in the foreground, and aggregate the reports they return.

If you can't spawn sub-agents, run the two reviews yourself one after another, each from its own brief below: Standards first, with its report written out in full, then Spec. Don't go back and revise the Standards report once Spec has started.

**Standards sub-agent prompt** should include:

- The diff command(s) from step 1 and the commit list. In work-in-progress mode, also the untracked file list, with the instruction to read each listed file in full: they're new, so the diff doesn't show their contents.
- The list of standards-source files you found in step 3, **plus the smell baseline from step 3** pasted in full (the sub-agent has no other access to it).
- The brief: "Report, per file/hunk where relevant, (a) every place the diff violates a documented standard: cite the standard (file + the rule); and (b) any baseline smell you spot: name it and quote the hunk. Distinguish hard violations from judgement calls: documented-standard breaches can be hard, but baseline smells are always judgement calls, and a documented repo standard overrides the baseline. Skip anything tooling enforces." Plus the regressions line below.

**Spec sub-agent prompt** should include:

- The diff command(s) from step 1 and the commit list. In work-in-progress mode, also the untracked file list, with the instruction to read each listed file in full: they're new, so the diff doesn't show their contents.
- The path or fetched contents of the spec.
- The brief: "Report: (a) requirements the spec asked for that are missing or partial; (b) behaviour in the diff that wasn't asked for (scope creep); (c) requirements that look implemented but where the implementation looks wrong. Quote the spec line for each finding." Plus the regressions line below.

If the spec is missing, skip the Spec sub-agent and note this in the final report.

**Regressions line**, appended to both briefs: "If you find a bug or regression that breaks no documented standard and no spec line (for example, an existing test now fails, or a code path now crashes), don't file it under your axis. List it separately under *Regressions*, with the evidence: the failing test and its output, or the hunk and the input that breaks it."

### 5. Aggregate

Present the two reports under `## Standards` and `## Spec` headings, verbatim or lightly cleaned. Do **not** merge or rerank findings, because the two axes are deliberately separate (see _Why two axes_).

Then, if either sub-agent listed any, put the regressions under `## Regressions`. When both found the same one, list it once.

End with a one-line summary: total findings per axis and in Regressions, and the worst issue _within each_ (if any). Don't pick a single winner across axes: that's the reranking the separation exists to prevent.

## Why two axes

A change can pass one axis and fail the other:

- Code that follows every standard but implements the wrong thing → **Standards pass, Spec fail.**
- Code that does exactly what the issue asked but breaks the project's conventions → **Spec pass, Standards fail.**

Reporting them separately stops one axis from masking the other.
