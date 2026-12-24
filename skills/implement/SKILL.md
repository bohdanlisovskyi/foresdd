---
name: implement
model: inherit
effort: medium
agents: [test-author, implementer, reviewer]
description: >
  Use to implement a feature from its tasks.json with test-driven development — writes a failing
  test first, makes it pass, refactors, gates, and commits per task. Triggers on "implement
  {slug}", "build {slug}", "TDD {slug}", "code up the tasks for {slug}", "/foresdd:implement {slug}".
  Reads docs/features/{slug}/tasks.json + the upstream artifacts, detects the repo's test/lint/vet
  commands stack-agnostically, builds a dependency DAG, and runs one of three modes — sequential
  single-agent TDD, an agent team (TeamCreate), or a dynamic Workflow — chosen from settings + DAG
  shape with graceful fallback. Hard-refuses if tasks.json is missing.
---

# Skill: implement

**Language — first step of every run.** Read `conversation_language` in `.claude/sdd.local.md` before anything else:
- `uk` → read [`../allocations/language.md`](../allocations/language.md), then write **every message to the user in Ukrainian, the final one included**, even when the request is in English.
- `en` → talk in English.
- `ask`, or no key / no file → follow [`../allocations/language.md`](../allocations/language.md): it says when to ask the user, once, and when not to.

Always English: files, commits, PRs, and the handoff headings (`What I did`, `Run next`, …). Text the user gave in Ukrainian is stored in English translation; quote the stored English line back to them.

The implementation engine. It turns `tasks.json` into committed, tested code through a strict TDD cycle per task — `SELECT → RED → GREEN → REFACTOR → GATE → COMMIT` — and orchestrates that cycle in one of three modes (sequential / agent-team / dynamic-workflow) picked by an unambiguous decision tree. Everything is stack-agnostic: the test, lint, and vet commands are **detected**, never hard-coded.

This file is the spine. Each step delegates to a file in `references/`.

## Owner

Tech Lead drives; the engine runs the cycle. The three subagents ship with the plugin: [`test-author`](../../agents/test-author.md) (RED), [`implementer`](../../agents/implementer.md) (GREEN/REFACTOR/GATE), [`reviewer`](../../agents/reviewer.md) (read-only review).

## Inputs

- `<slug>` — feature slug.
- `--from deliver` — optional, passed only by [`deliver`](../deliver/SKILL.md), which has already shown its banner and taken the go. It changes three interaction points and nothing else. (1) Step 7 skips the go/no-go question («started by deliver»), but the banner and run plan still print. (2) Step 4 **retries** tasks left `blocked` by an earlier run: re-running `deliver` after clearing a stop is the retry answer. (3) Anywhere the ladder would ask a human (escalation step 4: the test may encode a wrong AC), the task goes `blocked` with that reason and `stop_on_red` applies. It never guesses and never weakens the test.
- `--task <id>` — optional; run **exactly one task** and stop, for an orchestrator that hands out tasks itself. Asks nothing, always sequential, creates no branch, never touches the roadmap, refuses when a dependency isn't `done`, and does nothing (reporting success) when the task is already `done`. Full rules → [`./references/tdd-loop.md`](./references/tdd-loop.md) §Single-task run. The final message ends with an `SDD-RESULT` line ([`../allocations/handover.md`](../allocations/handover.md)).
- `--root <dir>` — optional; the repository to work in when it is not the working directory. Every path, git command and gate command resolves against it → [`../allocations/repo-root.md`](../allocations/repo-root.md).
- **Gate (hard refuse):** `docs/features/<slug>/tasks.json`. Missing → «run `tasks <slug>` first».
- Read for context (the agents read these directly, not via paraphrase): `spec.md` (AC), `data-model.md` + the **staged** migrations under `docs/features/<slug>/migrations/` (a `layer: migration` task **promotes** these into the live `migrations/` tree — see [`./references/inputs.md`](./references/inputs.md)), `contracts/openapi.yaml`, `test-plan.md`, `sad.md`, Accepted `adr/`.
- Settings: `.claude/sdd.local.md` — created with documented defaults by whichever of the six creating skills runs first (normally `specify` at the backbone start; `implement` creates it too if you jump straight here) per [`../allocations/settings-file.md`](../allocations/settings-file.md); values are tuned only by [`../config/SKILL.md`](../config/SKILL.md). Which keys this engine reads → [`./references/settings.md`](./references/settings.md).

## Protocol

1. **Preconditions.** Verify `tasks.json` exists and parses; load the upstream artifacts list. Detail → [`./references/inputs.md`](./references/inputs.md).
2. **Ensure the settings file (first thing, after this skill's own gate).** If `.claude/sdd.local.md` is absent, create it now from the canonical template — documented defaults + the self-documenting body — and patch `.gitignore`; if it exists, read it and never overwrite. The one procedure lives in [`../allocations/settings-file.md`](../allocations/settings-file.md). Creating is unconditional; **changing values is only ever offered by [`config`](../config/SKILL.md)**. Say the one-line creation notice from the canon (only when the file was just created). Which keys this engine then reads, and how model + effort resolve at dispatch → [`./references/settings.md`](./references/settings.md).
3. **Detect commands.** Run the stack-agnostic cascade (settings override → Makefile → package scripts → language manifests → Docker probe for the integration tier) to resolve unit / integration / lint / vet commands. Print what was detected. → [`./references/command-detection.md`](./references/command-detection.md).
4. **Build the DAG + resume.** Parse `tasks.json`, validate `deps` is acyclic, topologically sort into phases (Kahn). Compute `task_count`, `longest_chain`, `parallel_width`. Mark serialization lanes (`layer: migration`; tasks with overlapping `files_hint`). Read each task's `status` (absent = `todo`): `done` → skip; `in_progress` / `review` → reset to `todo` (never committed); `blocked` → ask retry or leave → [`./references/tdd-loop.md`](./references/tdd-loop.md) §Status protocol. **`--task <id>`** → the DAG is still built and validated, then narrowed to that one task (or its compile-coupled lane) with the checks in §Single-task run: unknown id, a dependency not `done`, or a dirty tree stop the run here, before anything is written.
5. **Pick the mode.** Run the decision tree (below; full form → [`./references/decision-tree.md`](./references/decision-tree.md)). Apply the guards. `--task` always resolves to sequential.
6. **Generate the run-plan.** Sequential → an ordered task list. Team → a shared TaskList with the full task text in each body. Workflow → a generated `Workflow` script (DAG → Kahn phases → fan-out pipeline → one `close-layer` writer per layer). → [`./references/team-exec.md`](./references/team-exec.md) / [`./references/workflow-exec.md`](./references/workflow-exec.md). When the session has `TaskCreate` / `TaskUpdate`, also create one native task per `T<n>` **after the step-7 go** — a mirror of the status files, never their source; no such tools → skip silently.
7. **Banner + go/no-go + branch + roadmap.** Print the banner — the active mode, the settings that drove it, the resolved per-role model + effort, the detected commands — and the **run plan** (the waves: which tasks run together, which wait, the serialized lanes) per [`./references/decision-tree.md`](./references/decision-tree.md) §Banner. The user sees exactly how the engine will behave before it acts. Then **ask once** (`AskUserQuestion`, phrasing per [`../allocations/style.md`](../allocations/style.md)): **Start the run** (Recommended) · **Change settings first** (stop here; nothing written — point at `/foresdd:config`, then re-run `implement`) · **Dry run only** (stop here; the banner + run plan + detected commands are the whole output, nothing written or committed). This is the last point where stopping costs nothing: after it, branches are created and code is committed. **No one to answer** (headless / non-interactive): skip the question, start, and say «started without confirmation — headless run» in the handoff. Only after **Start**: settle the branch per `branch_strategy` ([`./references/inputs.md`](./references/inputs.md) §Repo state). Then, if `docs/roadmap.md` exists and has a step for this feature, set that step's `Status: building` (unless it already is) and commit it alone per [`../allocations/write-and-commit.md`](../allocations/write-and-commit.md) — `implement: <slug> roadmap.md building` (honours `auto_commit: off` like every other commit). **`--task`** keeps the banner (one task, one wave) and skips everything else in this step: no question, no branch, no roadmap edit — the caller owns the branch and the roadmap.
8. **Execute** in the chosen mode. Every task runs the TDD cycle → [`./references/tdd-loop.md`](./references/tdd-loop.md), and **every transition is written to disk as it happens** — status + step in the task file, `tasks/tracker.md` and `tasks.json` (+ the native task list when present), by exactly one writer per mode (engine / lead / `close-layer`) → §Status protocol there. Each transition also prints **one progress line** to the user (`[2/8] T3 · GREEN ✓ — …`), plus a header when a new wave starts, so a long run is never silent → §Progress output there. A `layer: migration` task first **promotes** its staged migration(s) (`docs/features/<slug>/migrations/<NN>_*`) into the live `migrations/` tree — assigning the real sequence number / timestamp per the repo's convention, in ordinal order — *then* applies + reverts them; detail → [`./references/inputs.md`](./references/inputs.md).
9. **Per-task gate + commit.** After GREEN+REFACTOR: unit + (integration if available) + lint + vet must be clean, then commit task-scoped with trailers `SDD-Task: <id>` and `SDD-AC: <id>` (one per satisfied AC). Tasks in one **compile-coupled lane** (shared contract file in `files_hint`) pass one shared gate and one commit carrying every task's trailers — the sanctioned exception in [`./references/tdd-loop.md`](./references/tdd-loop.md) §COMMIT. The task's status files are set to `done` before the commit and ride in it. Escalation or `stop_on_red` → `blocked` with the reason (dependents too) → [`./references/escalation.md`](./references/escalation.md).
10. **Summary + hand off.** Print the **run summary table** — one row per task: status, commit SHA, gate per tier, ACs — then the AC coverage line (`ACs covered: 6/7 — AC-05 open (T4 blocked)`); format → [`./references/tdd-loop.md`](./references/tdd-loop.md) §Progress output. Then **emit the stage-handoff block** per [`../allocations/handover.md`](../allocations/handover.md) — *What I did* (the AC coverage line, commit count + the summary table above it, tasks left `blocked` with reasons) + *Needs your attention* (every `blocked` task with the exact command to resume: re-run `/foresdd:implement <slug>`; any NON-red integration tier; a headless start) + *Review* (the committed diff + `tasks/tracker.md`) + *Run next* (`/clear`, then `/foresdd:review <slug>` — a clean-context pass over the whole diff), then `/foresdd:ship <slug>`. In team mode the [`reviewer`](../../agents/reviewer.md) may also run per-task, but the authoritative independent review of the whole change lives in the `review` skill — `implement` does not self-certify. **`--task`**: the summary table has the one row, *Run next* names nothing (the caller decides what runs next), and the final line is `SDD-RESULT` per §Single-task run.

## Decision tree (compact)

```
parallel_eligible := isolation==worktree AND max_parallel>1 AND parallel_width>=2
                     AND (size in {M,L,XL} OR task_count>=4)

if team_mode AND parallel_eligible:                          → AGENT TEAM (TeamCreate) over the DAG
elif workflow_mode=="auto" AND parallel_eligible AND Workflow-available: → DYNAMIC WORKFLOW
else:                                                        → SEQUENTIAL single-agent TDD (topo order)
```

**Guards (apply before dispatch):** `team_mode` but not eligible → warn + downgrade to the next mode. `max_parallel>1` with `isolation: inplace` → clamp parallel to 1 (no two agents edit one tree). `workflow_mode: off` → never generate a Workflow. `tdd: false` → skip RED (warn loudly — you lose the safety net). `require_integration: always` but Docker absent → **BLOCK** before dispatch; `auto` → run unit-only and mark integration NON-red; `never` → skip the integration tier. Full table → [`./references/decision-tree.md`](./references/decision-tree.md). Graceful degrade: if `Workflow`/`TeamCreate` is unavailable at runtime, fall through to sequential.

## TDD cycle (per task)

`SELECT → RED → GREEN → REFACTOR → GATE → COMMIT`. The RED step is load-bearing: write the test first, run it, and **classify the first run** — GOOD red (assertion fails / unimplemented) vs BAD red (the test itself won't compile → fix the test) vs false-pass (green immediately → the test is too weak, strengthen it) vs NON-red (skipped because Docker is absent → governed by `require_integration`, counts as neither red nor green). Quote the failing line before writing any production code. Escalation on persistent red → [`./references/escalation.md`](./references/escalation.md): more-capable model → retry → split the task → if the test encodes a wrong AC, **ask a human** (never weaken the test) → rollback to the last green. `stop_on_red` decides halt vs drop-and-continue (dependents auto-block).

## Definition of Done

- Every task in `tasks.json` is either committed (test-first, gate-clean, `SDD-Task`/`SDD-AC` trailers) or explicitly reported as dropped/blocked with the reason.
- Unit gate green; integration green where available (or NON-red recorded with the policy reason); lint + vet clean per the detected commands.
- The active mode + settings + run plan were printed in the banner, and the user said **Start** (or the headless start is flagged in the handoff) before anything was written. Under `--task`: the five single-task checks passed before anything was written, exactly the named task (or its compile-coupled lane) changed status, and the run ended on its `SDD-RESULT` line.
- Every transition printed its progress line; the run ended with the summary table + AC coverage line.
- `tracker.md`, every task file and `tasks.json` reflect the final status + step of every task (they were updated at each transition, not only at the end); the summary reports the gate results and hands off to `review` (the independent review gate) — `implement` does not self-certify the whole change.
- The per-task GATE (unit + integration + lint + vet) is this skill's **structural self-check** ([`../allocations/self-check.md`](../allocations/self-check.md)); its results are reported in the handoff.

## Anti-patterns

- **Code before the test.** RED first, always (unless `tdd: false`, which warns).
- **Weakening a test to make it pass.** If the AC is wrong, ask a human and fix the AC; never edit the test to be less strict.
- **Skipping the RED classification.** A false-pass that looks green hides a useless test.
- **Parallel agents editing one working tree.** Parallelism requires worktree isolation — the guard clamps it.
- **Committing with a red or skipped gate** and calling it done. A NON-red integration tier must be labelled, not hidden.
- **Spawning a team for <4 tasks** — coordination overhead exceeds the gain; the eligibility check forbids it.
- **Claiming integration passed when Docker was absent.** Report NON-red honestly.
- **Status only at the end.** A tracker that jumps from `todo` to `done` tells nobody where a crashed run stopped. Write each transition as it happens.
- **A silent run.** Twenty minutes of nothing, then a wall of text. The user can't tell a stuck agent from a busy one. One line per transition, one header per wave.
- **Acting before the go.** Creating the branch, committing the roadmap or spawning agents before the user answered the step-7 question turns «Dry run» and «Change settings» into cleanup jobs.
- **Two writers of the status files.** Teammates and parallel workflow stages never write them; the engine / lead / `close-layer` does.

## References & template

`inputs.md` · `settings.md` · `command-detection.md` · `decision-tree.md` · `tdd-loop.md` · `team-exec.md` · `workflow-exec.md` · `escalation.md` — all in [`./references/`](./references/).
