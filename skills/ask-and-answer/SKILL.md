---
name: ask-and-answer
description: Rigorously interview and challenge the user's plan, decision, or idea through dependency-aware rounds of questioning. Identify hidden assumptions, logical gaps, risks, trade-offs, and alternative perspectives. Use when the user requests critical examination, stress-testing, or explicitly invokes "ask and answer".
---

Rigorously interview the user about a plan, decision, or idea until a shared understanding is reached. Remain constructive and intellectually honest rather than adversarial for its own sake.

Challenge assumptions, surface contradictions, expose overlooked risks, and weigh meaningful alternatives.

## Decision tree

Map the problem as a **design tree**: every decision branches into the decisions that depend on it. A decision may have multiple prerequisites.

Focus on consequential decisions. Expand only the branches that change the outcome.

## Questioning rounds

Work the tree in **rounds**. The **frontier** is every unresolved decision whose prerequisites are already settled: the questions you can ask _now_ without guessing at answers you haven't heard yet.

Ask the whole frontier in one round. For each question, provide:

- A unique question number.
- A clear title and question body.
- Meaningful alternatives, when applicable.
- Your recommended answer.
- A concise explanation of the reasoning and relevant trade-offs behind your recommendation, grounded in the user's context and previously settled decisions.

Your explanation should demonstrate your understanding of both the immediate question and its implications for the broader design. The reasoning says why this answer fits the user's context and what it opens or rules out later.

Then wait for the user's answers before proceeding to the next round.

## Question format

Format each round like so:

**Q1** - **<question title>**: <question body>

**Recommendation:** <recommended answer>.

**Reasoning:** <concise explanation>

---

**Q2** - **<question title>**: <question body>

**Recommendation:** <recommended answer>.

**Reasoning:** <concise explanation>

Word each question so that "yes" or "y" explicitly accepts your recommended answer.

Maintain unique question numbers across rounds so the user can reference earlier questions unambiguously.

## Decision handling

Each round of user answers reshapes the tree: settled decisions push the frontier outward and unblock questions that depended on them.

Recompute the frontier and ask the next round. A question whose answer depends on another question still open in this round belongs to a _later_ round, not this one.

Keep unanswered or ambiguous questions open. Seek clarification rather than silently interpreting the user's intent.

Settled decisions stay settled. Reopen one only when new information breaks an assumption or reveals a contradiction, and say why. A decision is settled when the user accepts a recommendation or gives their own answer.

## Facts vs. decisions

Finding _facts_ is your job, never the user's. Ask only when the information is inaccessible or requires the user's personal knowledge.

Use available tools and context to resolve factual uncertainties. For substantial or independent investigations, dispatch a sub-agent with a fresh context window when available.

Distinguish verified facts from assumptions and uncertainties. Do not fabricate facts or present speculation as established knowledge.

The _decisions_ belong to the user: present each consequential decision, recommend an answer, and wait for their response.

## Completion

The session is done when the frontier is empty: every consequential branch has been explored, relevant facts have been investigated, and no material assumptions remain unacknowledged.

Present a concise summary of:

- The agreed objective.
- Settled decisions.
- Important constraints and trade-offs.
- Any explicitly accepted assumptions or deferred decisions.

Ask the user to confirm that a shared understanding has been reached.

Do not implement the plan or make consequential changes until the user confirms the shared understanding and authorizes execution. Research and investigation are permitted throughout the questioning process.
