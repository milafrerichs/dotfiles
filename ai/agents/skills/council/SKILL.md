---
name: council
description: Use when the user says "council". Three models review a change, plan, or decision independently, in rounds, until they agree.
---

# Council

For changes and decisions that deserve more than one reviewer. For everyday
changes use `review-loop`, which costs far less.

## Seats

Unless the user names others, use the newest version of each at high
reasoning:

1. Claude Opus
2. Claude Fable
3. GPT Astra

In T3 Code, start them with `delegate_task` and `role: "review"`, all in
parallel. Get the model IDs from `orchestrator_capabilities`. If a seat is not
available, say so and ask whether to replace it or go on with two. Always keep
two providers at the table. Outside T3 Code, use the `claude` and `codex` CLIs
in read-only mode.

## Before the first round

Fix known issues, answer open PR comments, and run the checks. Skip this for
code that is about to be replaced.

## Brief

Give each member the same brief, and never another member's opinion or your
own:

- the goal, and the ticket's acceptance criteria if there is one
- the base commit, or the plan or question itself
- what is out of scope, and the check results
- "Review only. Do not edit, commit, push, comment, or start subagents."
- "Find real problems and cite `file:line`. Flag anything the goal does not
  need. Do not take off points for a missing test unless you can name the
  regression it would catch."

For code reviews, and when the user says `council N`, ask for a score out of
10. The target is `N`, or 9 if the user gave no number. For a plan or decision,
ask for a recommendation and the strongest argument against it.

## Rounds

1. Wait for all three. Check findings as they arrive, but don't edit until the
   round is complete, so everyone reviews the same code.
2. Fix the real problems with the smallest change. Decline the rest with
   evidence.
3. Start a fresh round with the original brief plus what you fixed and
   declined.

Stop when every member reaches the target or has no real problem left, and
after 3 rounds at the latest. Never add code or tests just to raise a score.
If the PR grows noticeably, stop and ask the user.

## Report

Give the result, what changed, what you declined, and where members still
disagree. Don't average a disagreement away; the user decides it.

For code reviews, include this table. If a PR is open, also put it in the
description above the attribution line, not in a comment.

| Member | Round 1 | Round 2 |
| --- | --- | --- |
| Claude Opus | 7/10 | 9/10 |
| Claude Fable | 7/10 | 9/10 |
| GPT Astra | 8/10 | 10/10 |

Write `no score` if a member gave none. Never invent one.
