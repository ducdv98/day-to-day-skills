---
name: handoff
description: Compact the current conversation into a handoff document for another session or agent to pick up.
argument-hint: "What will the next session be used for?"
disable-model-invocation: true
---

Write a handoff document so a fresh agent, which can't see this conversation, can continue the work.

If the user said what the next session is for, tailor the document to that and leave out what it doesn't need. Otherwise, aim it at the next unfinished step.

Settle two things first, from what the user said:

- **Is it a transfer?** It is when the work goes to another person or another machine, where this machine's paths don't exist. Otherwise it stays local.
- **Which tool will pick it up?** Claude Code, Codex, or not known.

## Where to save it

Save it as `handoff-<topic>-<YYYYMMDD-HHMM>.md` in the OS temp directory (`$TMPDIR`, else `/tmp`; `%TEMP%` on Windows), not in the workspace. If the user names another place, use that. Never overwrite an existing file. If you can't write the file, give the full document in the conversation and say it isn't saved.

## What goes in it

1. **Written**: the date and time, and this note to the next agent: every claim here was true when written but may have moved on, so check branches, tickets and files before acting on it.
2. **Goal**: what the user wants, and what the next session should do first.
3. **State**: the repo (its absolute path, or for a transfer its remote URL with any credentials removed), the branch (or detached HEAD), the `HEAD` commit, and any uncommitted changes, all read from git now rather than from memory. Then what is done, what is in progress, and what is blocked.
4. **Decisions and why**: what was settled, the reason, and what was ruled out, so the next agent doesn't reopen it. Include the user's constraints and preferences that still apply.
5. **Open questions**: what is undecided. Mark whose decision each one is.
6. **Unverified**: anything you assumed or didn't check. Claim something works only if this session showed it, and say how (the command and its result).
7. **References**: the specs, tickets, ADRs, research notes, prototype branches and commits to read.
8. **Suggested skills**, in two lists:
   - For the agent: model-invoked skills it should call the Skill tool with (with no Skill tool, open the skill's SKILL.md).
   - For the user to type: user-invoked skills, which the agent can't start. Write each the way the receiving tool takes it: `/d2d-skills:implement` in Claude Code, `$d2d-skills:implement` in Codex, or both if the tool isn't known. Use the prefix the skill is installed under; a skill installed outside a plugin has none.
9. **Send separately** (transfers only): everything the recipient needs that isn't in this document or already pushed. That covers uncommitted changes, unpushed branches and commits, and untracked or ignored files it relies on, such as notes under `.scratch/`. Name each one and what it's for.

Leave out any section with nothing to say, except **Written**, **Goal** and **State**.

## Rules

- **Point, don't copy.** Don't repeat what specs, tickets, ADRs, commits or diffs already say. Reference them by path, commit or URL: absolute paths when it stays local, repo-relative paths for a transfer.
- **Every reference must be reachable** from where the next session runs. Copy in the parts that matter from anything in temp. For a transfer, that means nothing in the document points at this machine: anything not pushed is copied in or listed under **Send separately**.
- **Redact** API keys, passwords, tokens and personal information. Say where a secret is found, never its value.
- **Only write the document.** Don't commit, push, or start the next session.

## Finish

Reread the document as if you had never seen this conversation, and fix anything that wouldn't make sense. Then give the user:

- The file's complete absolute path on this machine.
- A line to paste into the new session, ready to use as it is:
  - Local: `Read <absolute path>, then continue the work it describes.`
  - Transfer: `Open the attached <filename>, then continue the work it describes.`
- For a transfer, what to send: the handoff file, plus everything under **Send separately**.
- Any user-invoked skill to type next, written for the receiving tool as above.
- If it's in temp, a reminder that a reboot or cleanup can delete it, so copy it elsewhere if the next session isn't starting soon.
