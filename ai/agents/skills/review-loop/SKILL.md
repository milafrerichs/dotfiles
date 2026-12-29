---
name: review-loop
description: Use when the user says "review loop". One model from another provider reviews the change in a loop until it approves.
---

# Review Loop

A second model reviews the change, you fix what is real, and it looks again.
Works before or after a PR is open.

## Reviewer

Use the newest GPT Sol model at high reasoning, unless the user names another.
If a GPT model wrote the code, use the newest Claude Opus instead, so the
reviewer is never from the author's provider.

- **In T3 Code:** `delegate_task` with `role: "review"`. Get the model ID from
  `orchestrator_capabilities`.
- **Elsewhere:** `codex exec --sandbox read-only -m <model>` with the brief,
  or `claude -p` with the brief and diff.

If that model is not available, say so and ask. Don't switch silently.

## Limits

- At most 3 rounds, or 5 for security, permissions, data loss, or concurrency.
- Stop early once a round has only nits.
- Stop and ask the user if fixes grow the PR noticeably.

## 1. Scope

Run `git fetch`, then find the base commit with
`git merge-base HEAD origin/<base>`. The base is the PR's base or the repo's
default branch. For uncommitted work only, use `HEAD`. Keep unrelated changes
out, and ask if they overlap. Run the relevant checks and note
`git diff --shortstat <base>`.

## 2. Brief

```
Review only. Do not edit, commit, push, comment on PRs, or start subagents.
Repo: <absolute path>
Base: <sha> (`git diff <base>`, plus untracked files in `git status --short`)
Intent: <1-2 sentences, with the ticket's acceptance criteria if there is one>
Out of scope: <scope>
Checks: <results, including what is missing or already failed before>

Read the surrounding code. Find real bugs, broken callers, and mismatches with
the intent. Skip style unless it hides a bug. Prefer the smallest change.
Flag code, layers, options, or tests the intent does not need, and say whether
to delete or simplify them.
Ask for a test only if you can name the realistic regression that existing
checks miss.

Severity: blocker (intent is broken), should (a bug callers will hit), nit.
Reply format:
VERDICT: APPROVE or CHANGES
S1 [blocker|should|nit] <file>:<line> <issue>. Fix: <suggestion>
```

## 3. Findings

Check each finding and its severity yourself.

- **Agree:** make the smallest fix and prove it works.
- **Disagree:** answer with evidence: `file:line`, a test, or output.
- **Nit or out of scope:** decline in one line and list it as a follow-up.

Then rerun the checks and compare the diff size.

## 4. Next round

Needed only if a blocker or `should` is open or disputed, or if behavior
changed since the last review. Send the original brief, what you fixed or
disputed, and the new diff. Ask the reviewer to check only those, and to mark
each earlier ID `resolved` or `still open: <reason>`.

## 5. Finish

Approved means no open blocker or `should` on the current diff. Running out of
rounds is not approval: give both sides in 2-3 lines each and let the user
decide.

Don't push during the loop, and afterwards only if the user asked. If there is
a PR, add this line above the attribution in its description:

`Reviewed with review-loop: <N> rounds with <model>. Verdict: <approved|open items>.`

Report the rounds, the model, diff size before and after, what changed, what
you declined, and whether you pushed.
