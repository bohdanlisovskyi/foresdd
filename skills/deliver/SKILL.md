---
name: deliver
model: inherit
effort: medium
agents: []
description: >
  Use to carry a planned feature from tasks.json to an open pull request unattended — the
  orchestrator for the delivery half of the pipeline. Triggers on "deliver {slug}", "autopilot
  {slug}", "run {slug} to a PR", "implement, review and ship {slug}", "/foresdd:deliver {slug}".
  Runs implement → review (policy auto) → ship (policy auto) in this session, reads each stage's
  result from disk, and stops at the first point a human is needed (a blocked task, an escalated
  review finding, a stale review, a red gate) with the one command that clears it. Resumable:
  re-running picks up at the first stage not yet done. Never merges. Hard-refuses if tasks.json is
  missing.
---

# Skill: deliver

**Language — first step of every run.** Read `conversation_language` in `.claude/sdd.local.md` before anything else:
- `uk` → read [`../allocations/language.md`](../allocations/language.md), then write **every message to the user in Ukrainian, the final one included**, even when the request is in English.
- `en` → talk in English.
- `ask`, or no key / no file → follow [`../allocations/language.md`](../allocations/language.md): it says when to ask the user, once, and when not to.

Always English: files, commits, PRs, and the handoff headings (`What I did`, `Run next`, …). Text the user gave in Ukrainian is stored in English translation; quote the stored English line back to them.

The spec side of the pipeline (`interview` → `specify` → … → `tasks` → `plan-tests`) is a
conversation with a human, and stays one. `deliver` runs the **delivery side**: the three stages
that, once the tasks are agreed, need judgment only when something goes wrong.

```
tasks.json (agreed by a human)
  → implement            TDD per task, commits with SDD-Task / SDD-AC trailers
  → review --policy auto rule-table resolution + bounded fix → delta-review loop
  → ship   --policy auto verify, changelog, push the feature branch, open the PR (draft by default)
  → a human reviews and merges the PR
```

`deliver` is **thin on purpose**: it owns ordering, resume, stop conditions and the summary,
nothing else. All the work and all the safety rules live in the stages: TDD and the gates in
`implement`, the rule table in [`../review/references/auto-policy.md`](../review/references/auto-policy.md),
the push rules in [`../ship/references/auto-policy.md`](../ship/references/auto-policy.md).
`deliver` never does a stage's job itself, never retries a stage that stopped, and never relaxes
a stage's rule.

## Owner

Tech Lead. Running `deliver <slug>` **is** the approval of the tasks and the opt-in to unattended
review and ship for that run.

## Inputs

- `<slug>` — feature slug.
- `--until implement|review|pr` — optional, default `pr`: the last stage to run. `review` stops
  after a PASS review, so you open the PR yourself.
- **Gate (hard refuse):** `docs/features/<slug>/tasks.json` exists and parses, and `spec.md` +
  `sad.md` exist. Missing → «run `/foresdd:tasks <slug>` first» (or `specify` / `design` for the
  missing one), **Blocked** handoff, nothing written.
- **Soft check:** on an M/L/XL feature (`.size`) with no `test-plan.md`, continue, but put «no
  test plan: review traces ACs without the AC→test map, run `/foresdd:plan-tests <slug>` to add
  one» in *Needs your attention*.
- Settings, read only (`deliver` creates no settings file and changes no keys):
  `review_fix_rounds` and `ship_pr_mode` apply as the stages read them, and `auto_commit` is
  checked in preflight. `review_policy` / `ship_policy` are **overridden for this run** because
  `deliver` passes `--policy auto`. Your settings file is not touched.

## Protocol

1. **Gate.** As in Inputs. A refusal writes nothing.

2. **Preflight — stop before anything runs if the run can't finish cleanly.**
   - **Clean tree.** `git status --porcelain` must be empty (gitignored files don't count).
     Uncommitted work → stop: «commit or stash first, `deliver` commits on its own».
   - **Commits on.** `auto_commit: off` → stop. Review deltas, staleness checks and the PR all
     read commits, so an unattended run can't work without them. Point at `/foresdd:config`.
   - **Not mid-merge or rebase**, and HEAD is not detached → stop.
   - **Forge probe (informational).** Remote host + `gh auth status` / `glab auth status`. No
     remote or no auth → the run still goes, ship will print the PR commands instead of opening
     the PR. Say so in the banner, so nobody expects a PR URL.

3. **Resume — find the first stage not yet done, from disk only.**

   | Stage | Done when | Otherwise |
   |---|---|---|
   | implement | every task in `tasks.json` is `done` | run it, skipping `done` tasks (its own resume) |
   | review | the latest `_review/review-*.md` is `gate: PASS` **and** no commit outside `docs/` since its `base:` head | run it. If the latest is PASS but stale, pass `--delta`. A CHANGES REQUESTED record selects delta mode on its own |
   | ship | `changelog.md` was committed after that PASS review | run it |

   When ship is already done, report the PR state (`gh pr view` / `glab mr view`, or the
   commands the last run printed) and finish with **Done**. Don't re-run ship over its own
   output. Stages past `--until` are listed as `not requested`.

4. **Banner + go/no-go.** Print, in this order:
   - the stage plan, with each stage marked `done` / `to run` / `not requested`;
   - the policies for this run: `review auto · fix rounds <N>` and `ship auto · PR <draft|ready>`,
     each with its source;
   - the forge line from preflight;
   - the hard lines: «never merges · never pushes to the default branch · never force-pushes ·
     anything that would change the spec comes back to you».

   Then ask once (`AskUserQuestion`, phrasing per [`../allocations/style.md`](../allocations/style.md)):
   **Start (Recommended)** · **Until review only** (as `--until review`) · **Dry run** (stop
   here; the banner is the whole output). This one answer is also `implement`'s go (step 5).
   **No one to answer** (headless, e.g. `claude -p "/foresdd:deliver <slug>"` in CI): start
   without asking, and say «started without confirmation — headless run» in the handoff.
   Invoking `deliver` is the explicit opt-in. The auto policies are never inferred from
   headlessness alone; that inference is exactly what `deliver` exists to make explicit.

5. **Run the stages in order, one at a time, through the Skill tool**, each with its arguments.
   After each stage, **read its result from disk** (not from the stage's prose) and decide:

   | Stage, invoked as | Read after it | Continue when | Stop when |
   |---|---|---|---|
   | `foresdd:implement` `<slug> --from deliver` | `tasks.json` statuses + `tasks/tracker.md` | every task `done` | any task `blocked`, or the stage refused (a gate) |
   | `foresdd:review` `<slug> --policy auto` (+ `--delta` per step 3) | the newest `_review/review-*.md` | `gate: PASS` | `gate: CHANGES REQUESTED` (escalations), or no new record (the stage refused) |
   | `foresdd:ship` `<slug> --policy auto` | the stage's handoff status + `git log` for the `ship:` commits | the ship commits exist (PR opened, or commands printed for a manual forge) | a Blocked handoff (stale review, red gate, AC spot-check failed, push refused) |

   - **Between stages,** print one progress line: `[deliver 2/3] review — PASS (round 1, 2
     fixed, 1 deferred → PR)`. A stage's own progress output stays as it is.
   - **A stop ends the run.** `deliver` doesn't retry a stage, doesn't work around a stop, and
     doesn't run a later stage. The stage already left its state on disk for the next run.
   - **Context.** Each stage re-reads everything it needs from disk, so `deliver` carries
     nothing from one stage to the next except the slug and the step-3 decisions. Don't summarize
     a stage's findings into the next stage's arguments.

6. **Summary + handoff.** Emit the stage-handoff block per [`../allocations/handover.md`](../allocations/handover.md):
   - **Heading:** `✅` when the PR is open (or ready to open) and nothing needs attention, `⚠️`
     when it is open with caveats, `⛔` when the run stopped.
   - **What I did:** one line per stage (`implement — 6/6 tasks, 7 commits` · `review — PASS,
     round 1 of 2, 2 auto-fixed, 1 deferred → PR` · `ship — draft PR #42` or `commands printed`),
     plus the total commits on the branch.
   - **Needs your attention:** collected from the stages' own handoffs, never invented: blocked
     tasks with reasons, escalated findings, auto-deferrals addressed to the PR reviewer, the
     forced-draft reason, a headless start, a missing test plan.
   - **Run next:** on success, **Done**: the PR URL, «merging is your call». On a stop, the one
     command that clears it (from the stage's own handoff), **then `/foresdd:deliver <slug>`**,
     which resumes at that stage.

## Definition of Done

- The gate and preflight ran before anything was written. A refusal or preflight stop left the
  repo untouched.
- The banner showed the stage plan, the policies and their sources, the forge line and the hard
  lines, and the user said Start (or the headless start is flagged in the handoff).
- Every stage that ran was invoked through its own skill, with `--policy auto` for review and
  ship. Every continue/stop decision was read from disk.
- The run ended at the PR, at `--until`, or at the first stop, never past a stop.
- The handoff names every stage's outcome and everything that needs a human, and on a stop
  names the clearing command followed by `/foresdd:deliver <slug>`.
- Structural self-check ([`../allocations/self-check.md`](../allocations/self-check.md)): after
  the run, (1) `git status --porcelain` is empty, (2) no commit landed on the default branch,
  (3) no merge commit or force-push happened, (4) the statuses in the handoff match the files on
  disk (tasks.json, the newest review record, the ship commits). The result is one `self-check:`
  line in *What I did*.

## Anti-patterns

- **Doing a stage's work inside `deliver`.** If `deliver` writes code, resolves a finding or
  drafts a changelog itself, the stage's rules (TDD, the rule table, the push rules) are bypassed.
- **Retrying a stopped stage.** A blocked task or an escalated finding is a question for a human.
  Running the stage again doesn't answer it, it only spends tokens.
- **Trusting a stage's prose over the disk.** «All tasks done» in a summary is not
  `tasks.json`.
- **Turning auto on silently for a later manual run.** `--policy auto` is passed per run.
  `deliver` never writes `review_policy` / `ship_policy` into the settings file.
- **Starting on a dirty tree.** Someone's uncommitted work ends up inside an agent's commits.
- **Re-running ship over a shipped feature.** That gives you a second changelog entry and a
  second PR attempt. Report the existing PR instead.

## Example invocation

> **User:** «/foresdd:deliver checkout-discounts»
> **Skill:** gate ✓ (tasks.json 6 tasks, spec.md, sad.md). Preflight: clean tree, commits on,
> remote github.com, `gh` authenticated. Resume: all stages to run. Banner: implement → review
> (auto, 2 rounds, settings) → ship (auto, draft, settings). Hard lines listed. *Start*.
> `[deliver 1/3] implement — 6/6 done, 6 commits` · `[deliver 2/3] review — round 0: 1 stage-1
> localized → fixed via fix (round 1), delta review PASS, 2 minors deferred → PR` ·
> `[deliver 3/3] ship — gate green, AC-01/03/04 verified, draft PR #128 (forced: deferred
> findings)`. Handoff ⚠️: Needs your attention lists the 2 deferred minors. Run next: **Done**,
> PR #128, merging is your call.
