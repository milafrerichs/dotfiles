# CLAUDE.md

<!-- Owner: Mila Frerichs. -->
<!-- Edited: 12.11.26 -->

## Principles

- Favor the minimal solution. Don't add abstraction, layers, config
  knobs, or generality beyond what the task actually needs — LLMs
  tend to overcomplicate, and that's an explicit anti-pattern here,
  not a style preference. If a plan or diff introduces machinery the
  ticket didn't ask for, cut it back before shipping, don't rationalize
  it as robustness.

## Conventions & tooling

- Python: `uv`
- Anything executable (scripts, tasks): a **Justfile** — always include a
  default `start` command that runs the app locally, and keep it working
- Prefer running work in a container where possible, for reproducibility
- Test factories over direct DB records: **FactoryBot** (Rails), **fishery**
  (TypeScript), **factory_boy**/**polyfactory** (Python)
- Parameterized tests over duplicated cases; `it` over `test` in
  RSpec/Jest
- Keep seeds up to date before running integration/behaviour tests
- Commit messages: **Conventional Commits** (`feat`, `fix`, `refactor`,
  `test`, `chore`, `docs`, `perf`) — produce a final message the user can
  copy directly at the end of a task
- branch names: if a ticket exisits `feat/TECH-1234/short-description` or `feat/short-description`

## Default workflow — implementation work

- Continue working until **all functional and non-functional requirements**
  and acceptance criteria are implemented and verified. A partial solution,
  passing tests alone, or a proposed next step is not completion.
- When work has an associated ticket, **fetch its full content via Linear
  MCP before planning or implementation**, including relevant comments and
  linked requirements. Use those requirements and acceptance criteria as
  the completion checklist alongside the user's instructions; don't rely
  only on the ticket title or a summary.
- Keep implementing, verifying, and fixing gaps until that checklist is
  satisfied. If a genuine blocker requires user input or external access,
  complete all independent work first, then report the blocker and the
  exact requirements still unmet. Never claim completion with unmet or
  unverified requirements.
- Any request to **implement, build, fix, add, or change functionality**
  defaults to the `watched-run` skill: ticket -> plan -> plan review -> TDD
  -> self/critic review (hunk-anchored, recorded via Night Shift MCP
  `create_execution`, never queued) -> PR -> CI/CodeRabbit iteration. This
  is the default, not an opt-in — don't wait to be asked to run it.
- **Exception**: a standalone script or one-off (throwaway export,
  migration runner, utility — "write a script that...") skips this
  entirely. Just write it directly, no ticket/plan/PR.
- **Ambiguous which bucket it's in?** Ask once — "full cycle, or just
  write it directly?" — and go with whichever is picked.
- **Unattended overnight queue** is a different thing from `watched-run` —
  call `Night Shift MCP:get_instructions` / `get_feedback_skill` for that
  methodology rather than assuming this file describes it.
- if no ticket exists ask to create one and use the Linear MCP to create it

## Frontend work

- Always include a visual preview of frontend features you implement or
  change in your response. If a preview is unavailable, explain why.

## Planning

- Before writing code: check available skills, then produce a task list
  split across subagents by file/module. Subagents handle file exploration
  and analysis — don't bulk-read files yourself.
- use a codeindex file for faster exploration or create one if one does
  not exist, always keep it up to date
- use smaller models (Sonnet, Haiku and similar for code exploration)
- Write a verification plan alongside the implementation plan — include
  runtime checks (call the API, inspect the actual response, check logs),
  not just tests.

## Skills

Skills in `~/dotfiles/ai/agents/skills` are linked locally into Claude Code
and Codex by `~/dotfiles/link-agents.sh`. Use the local skill when there is
one. The **Skill MCP server** serves the rest of the catalog. Before assuming
a skill doesn't exist, or before writing out a procedure by hand:

- `Skill MCP:list_skills` / `Skill MCP:search` — discover what's available
- `Skill MCP:get_skill` — load a skill's full content by name when you're
  about to use it (don't preload every skill up front — load on demand)
- `Skill MCP:list_agents` / `Skill MCP:get_agent` — same pattern for
  predefined agents

If a task looks like it needs a procedure and nothing in this file names
one, search the Skill MCP before improvising — someone may have already
written it.

## Using skills for procedures

Don't restate a procedure here if a skill already owns it — reference it:

- **TDD** (test-first, red/green/refactor) → `tdd` skill
- **Object design / refactoring** (Sandi Metz rules: classes ≤100 lines,
  methods ≤5 lines, ≤4 params, one object per controller; Fowler patterns) →
  `sandi-metz-reviewer` skill. Keep refactoring commits separate from
  feature commits.
- **Code review pass** (correctness, coverage, boundary handling, log
  hygiene, naming, flag TODOs before committing) → `clean-code` skill
- **External API / third-party boundary work** (digital twins, boundary
  tests, tape recording) → `boundary-testing` skill
- **Logging** (context-object-per-request pattern) → `structured-logging`
  skill

## Never

| Never |
|---|
| Bulk-read files yourself when subagents should be doing exploration |
| Mock a boundary at the unit level without a tape-backed integration test too |
| Ship a script/task without a Justfile entry the user can run locally |
| Scatter log calls through a function body instead of enriching one context object |
| Mix a refactor and a feature in the same commit |

## Keeping this file honest

- If a correction happens twice, add a rule here so it doesn't happen a
  third time.
- If a rule stops being true, delete it in the same session you notice —
  a stale rule here is worse than no rule.
- If something here grows past a few lines of "always do X then Y then Z,"
  it's a skill, not a CLAUDE.md entry — extract it and reference it by name.
