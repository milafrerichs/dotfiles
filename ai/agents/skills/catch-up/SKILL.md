---
name: catch-up
description: Use when the user says "catch up" or "catch me up", to get back into an old thread, PR, or ticket. Checks whether the work is still needed, then recommends dropping it or brings it up to date and says where it stands.
---

# Catch Up

Get the user back into old work in 15 seconds of reading, or show that it can
be dropped.

"Catch up" authorizes: reading everything, merging the base branch into this
thread's own branch, pushing that merge without force, and settling the thread
when its PRs are already merged. Everything else needs the user's OK first:
closing a PR or issue, commenting, changing a Linear ticket, force-pushing, or
merging a PR. Never touch a teammate's PR.

## 1. Check the live state

Don't trust the thread's own account; it is old. Re-read the thread for the
goal and the user's last decision (`t3_thread_read` if it was compacted), then
fetch `origin` and check:

- **PRs:** state, checks, unresolved review threads, conflicts. Include every
  PR of this thread; there can be one per repo.
- **Ticket:** status, blockers, and newer comments in Linear, if there is one.
- **Dependencies:** is the PR stacked on another one, or paired with a
  frontend or backend PR? Did that one merge, change, or stall? Which has to
  deploy first?
- **Need:** does the problem still exist on the base branch? Has someone else
  fixed it, or got further in an open PR?

The base branch is the PR's `baseRefName`. Without a PR, it is the repo's
default branch, which is not always `main`.

## 2. Pick one

- **DONE:** everything is merged and nothing is left. Report it, name any
  ticket still open, and settle the thread.
- **DROP:** clear evidence that the work is obsolete, replaced, or no longer
  worth it.
- **CONTINUE:** still needed, or dropping is a close call.

## 3A. DROP: recommend, then wait

Show the evidence (link the PR, commit, or ticket that proves it) and list
exactly what you would do. Ask for one OK covering the whole list:

1. Close our PRs, and issues we opened, with a one-line reason. If a
   teammate's open PR replaces ours, leave the shared issue or ticket open.
2. Comment on that teammate's PR that ours was closed in favor of theirs. Use
   the `leaving-pr-comments` skill.
3. Set the Linear ticket to the status you propose.
4. Stop processes this thread started (dev servers, watchers, temporary
   databases), only by recorded handle, never by port or name pattern.
5. Unwatch the PR and settle the thread (`unwatch_pull_request`,
   `t3_thread_organize` with `settle`).

After the OK, do them in order. If one fails, say so and leave the thread
unsettled. Never delete uncommitted files or the worktree; mention them.

## 3B. CONTINUE: bring it up to date

1. Read what changed on the base branch since this branch left it. Look for
   changed APIs, moved or deleted code, new migrations with the same number,
   and new rules. A clean merge does not prove the work still fits.
2. If the approach no longer fits, stop. Describe the smallest rewrite under
   "Next step" instead of merging.
3. Otherwise merge the base branch in, run the checks for the touched area,
   and push. Don't rebase a pushed branch. If the user has uncommitted edits,
   leave them alone and skip the merge.
4. If a stacked PR's parent has merged, point out that it needs a new base.

## 4. Summary

Plain English, readable on a phone. No commit logs, no walk through the diff.

- **What this is:** one sentence on the problem and why it still matters.
- **Where it's at:** PR and ticket links, what is built, CI and review state,
  and what you just updated.
- **What's left:** 1-3 bullets of real blockers or remaining work.
- **Next step:** one action or one decision, with your recommendation first.

Say what you could not check. Leave the thread unsettled.
