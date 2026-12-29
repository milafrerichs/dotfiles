---
name: babysit-pr
description: Use when the user asks to babysit, watch, or monitor a pull request through CI and review.
---

# Babysit PR

Get the PR to the point where the user can merge it. Never merge it, enable
auto-merge, or close it unless the user asked for that on this PR.

## Waiting

First handle the checks and comments that are already there. Then:

- **In T3 Code:** call `watch_pull_request` and end your turn. It wakes you.
  The watch stays on, so don't call it again after a wake. Call
  `unwatch_pull_request` before you hand back or ask a question.
- **Elsewhere:** run `gh pr checks <pr> --watch` once in the background, then
  read comments and reviews when it exits. Don't write your own polling loop.

Some repos have no CI or no review bot. Check what this PR really has, and
don't wait for something that will never report. No checks is not the same as
green: run the repo's checks locally and say so.

If a wake needs no action, end your turn without a status message.

## CI

Look only at results for the latest commit. Read the log before deciding
whether a failure is real. Rerun a flaky job once; if it fails again, treat it
as real. Never skip or weaken a test to get to green.

## Review comments

- Check each finding against the code before you change anything.
- **Right:** make the smallest fix, prove it, push, and resolve the thread.
- **Wrong or not worth it:** reply with the reason, then resolve it.
- **From a person:** fix clear requests. Take design questions and
  disagreements to the user before replying, and let the reviewer resolve
  their own threads.

Let CodeRabbit finish if it is running, and give every finding a fix or a
reply. If it skipped the PR or hit a rate limit, report that and move on.

Use the `leaving-pr-comments` skill for every reply. Batch fixes into one push
where you can, because each push restarts CI and the bots.

If review fixes start to grow the PR noticeably, stop and ask the user.

## Keeping up with the base branch

Compare with the PR's own base (`baseRefName`), which may be `dev` or another
PR's branch. If the PR is behind, conflicted, or new base commits touch its
files, merge the base in and rerun the checks. Don't rebase or force-push once
the PR is open.

If another PR has made this one obsolete, unwatch it, show the evidence, and
ask before closing.

## Handing back

The PR is ready when, on the latest commit, checks pass, every review thread
is answered, nobody still requests changes, and it merges cleanly. Report the
link, what you fixed, what you declined and why, anything unverified, and
whether another PR has to merge or deploy first.
