# Fallbacks — when a Claude Code mechanism isn't available in the session

> **Reference-only.** Not a skill. The skills are written against Claude Code's mechanisms
> (`/foresdd:<name>` invocation, `AskUserQuestion`, named plugin subagents, `TeamCreate` /
> `Workflow`, the native task list, design-tool MCPs). Not every session has every one of them —
> a headless run, a plan without a model tier, an MCP that isn't connected. This file is the single
> table of what each stage does instead.

## The table

| Mechanism (as written in the skills) | Normal | When it's unavailable in this session |
|---|---|---|
| Ask the user (`AskUserQuestion`) | the native tool | numbered questions in plain text — **stop and wait** for the answer, never assume one. A non-interactive/headless run (no human can answer) stops before any write — see *Interview interaction exception* — **unless** the run was started with an explicit `--policy auto` (`review`, `fix`, `ship`) or `--task <id>` (`implement`), or the skill names its own headless behaviour (`implement`'s and `tasks`' checkpoints). Those replace every question with a written rule, so they write what the rule says and nothing more — see *Unattended runs* |
| Spawn a subagent (`subagent_type: "foresdd:researcher"`) | the named plugin agent | the documented fallback (usually `general-purpose` with the same prompt), or run the agent file's instructions **inline** — an inline run is a self-check, never an independent clean-context critique; name it as such in the handoff |
| `TeamCreate` / `Workflow` (the `implement` engine modes) | native | sequential single-agent TDD — the documented fallback floor |
| `Agent` tool inside a `Workflow` agent (it has none) | the named plugin agent | the agent's instructions **inline**, named in the handoff. `review` records `reviewer: inline (not independent)`. A workflow that needs an independent review runs `foresdd:reviewer` as its own workflow agent and passes the report: `review --reviewer-report` |
| `model:` / `effort:` / `judgment_model` tier | honored | retry the dispatch once on `model: inherit` and continue — canonical in [`agent-roster.md`](./agent-roster.md) §Model availability |
| Native task list (`TaskCreate` / `TaskUpdate` — `implement` mirrors task status into it) | the native tools **when the session has them** (newer models expose them only with `CLAUDE_CODE_ENABLE_TODO_TOOLS`) | skip silently; `tasks/tracker.md` + `tasks.json` stay the source of truth |
| Design-tool MCP (Figma / Pencil — used by `design-system` / `screens`) | the session's connected Figma / Pencil MCP tools, per the committed `docs/design-system.md` `tool` choice. ⚠ Pencil MCP writes into the app's **active document** and ignores `filePath` — verify identity via `get_app_state` before any write, and only the user's Cmd+S persists to disk | **`code` mode**: inline markdown wireframes in `screens.md` + a **named degradation** — frontmatter `tool: code` + `degraded_from: <canon tool>`, one line in the manifest §Source and the handoff — never a blocked stage |
| Fresh context between stages | `/clear` | — (always available; recommended, never required — see [`handover.md`](./handover.md)) |

## Interview interaction exception

`interview` detects the **actual available question channel**. Use `AskUserQuestion` if present;
otherwise ask in plain text and wait. Decision questions may have options; factual questions may
be open text. Follow its adaptive exception in [`style.md`](./style.md). A non-interactive/headless
run stops before writes or helpers; a missing `AskUserQuestion` alone does not mean no human can
answer. Inline helper fallback is a self-check, never an independent clean-context critique.

## Unattended runs

A headless run never **infers** permission to write. It gets it only from an explicit flag on the
invocation (or the matching key in `.claude/sdd.local.md`):

| Flag | Skill | Replaces the questions with |
|---|---|---|
| `--policy auto` | `review` | the rule table ([`../review/references/auto-policy.md`](../review/references/auto-policy.md)) |
| `--policy auto` | `fix` | regressions only, everything else escalates ([`../fix/references/triage.md`](../fix/references/triage.md) §Unattended) |
| `--policy auto` | `ship` | stop-or-proceed rules ([`../ship/references/auto-policy.md`](../ship/references/auto-policy.md)) |
| `--task <id>` | `implement` | the single-task checks; a human question blocks the task ([`../implement/references/tdd-loop.md`](../implement/references/tdd-loop.md) §Single-task run) |

Each of these ends its final message with an `SDD-RESULT` line ([`handover.md`](./handover.md)), so
the caller learns how the run ended without a person reading it. Without such a flag, a headless
run of a skill that asks questions stops before its first write.

## The rule

When a mechanism is unavailable, **degrade to the fallback in the table — never block the stage**
on a missing session feature. Every degradation is named out loud in the stage-handoff block's
*Needs your attention* section ([`handover.md`](./handover.md)), so the user knows what ran in a
weaker form.
