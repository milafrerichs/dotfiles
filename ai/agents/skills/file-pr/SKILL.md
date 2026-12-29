---
name: file-pr
description: Use when the user asks to file, open, or create a pull request. Writes a short PR that leads with the problem.
---

# File PR

If `watched-run` is active, its ship gate still applies; use this skill for
the title and description.

## Before filing

1. Check whether this branch already has a PR. If so, update that one.
2. Find the right base: the parent branch for stacked work, otherwise the
   repo's default branch (`gh repo view --json defaultBranchRef`). It is not
   always `main`.
3. Read the full diff against that base. Everything in it should serve the
   goal; a refactor belongs in its own commit.
4. Run the repo's checks, and follow its `AGENTS.md` or `CLAUDE.md`.
5. Look for a PR template: `pull_request_template.md` (any case) or a
   `PULL_REQUEST_TEMPLATE/` folder, in `.github/`, the root, or `docs/`.

## Title

Follow the titles of recently merged PRs in that repo, since conventions
differ: some start with the ticket (`[TECH-1234] ...`), others use
Conventional Commits. Say what gets better, not which mechanism changed:

- Bad: `perf(server): negotiate permessage-deflate on the websocket`
- Good: `perf(server): cut websocket frame size by 70% with gzip`

## Description

If the repo has a PR template, follow it: keep its headings, order, and
checklists, and tick only what you really did. Put the text below in the
section where it belongs, such as the problem and solution under "Description"
or "Summary", and verification under "Testing". Apart from verification, add a
section of your own only for something important that fits nowhere. Mark
sections that don't apply as `N/A` rather than deleting them. Read the template
yourself, because passing a body to `gh pr create` or `pull_request_create`
skips it.

With or without a template, open the description with the problem in plain
words, taken from the user's request, then the solution in a sentence or two.
Don't open with a list of changes:

- Bad: "Removed implicit workspace carry-over from every entry point. Deleted
  `buildContextualThreadOptions` and the sidebar's seed-context code."
- Good: "New threads ignored my 'new worktree' default when started from an
  existing worktree. Now the default always applies."

Then add what applies, in the matching template section if there is one:

- **Before you merge:** breaking changes, migrations, deploy order, and the
  stacked or frontend/backend PR it depends on, with links. Without a
  template, put this right after the opening.
- **Preview:** a screenshot for visible frontend changes.
- **Ticket:** the Linear ID, if there is one.

### Verification

Always include this section. Use the template's testing section if it has one,
otherwise add `## Verification`. Cover:

- **Checks:** what you ran and its result.
- **API requests:** when the change adds, changes, or calls an API, list each
  request you really made and what you confirmed in the response or the stored
  data, not just the status code:

  | Request | Sandbox | Result | Verified |
  | --- | --- | --- | --- |
  | `POST /campaigns` with a valid body | local | 201 | row saved with the right type |
  | `POST /campaigns` with the same body again | local | 409 | no second row |

- **Not verified:** what you did not run or could not check, and why.

Send requests only to a sandbox, a local instance, or a test account, never to
production, and name which one you used. A mocked test is a check, not an API
request. If the change touches an API and you have made no requests yet, make
them before filing. If you can't, write `API requests: none` with the reason.
Never list a request you did not make. Leave out tokens and customer data.

End with the attribution line your harness prescribes. If it has none, use
`Created with <model> in <harness>.`

Check title, body, and attachments for secrets and customer data.

## Filing

In T3 Code use `pull_request_create`, which also links the PR to the thread.
Otherwise use `gh pr create`. Open a real PR, not a draft, so CI and CodeRabbit
run.

CodeRabbit can skip a stacked PR because its base is not the default branch.
If it did, say so and offer to post `@coderabbitai review` or to run
`coderabbit review --agent --base <base>` locally.

If the user also asked to watch it, continue with the `babysit-pr` skill.
