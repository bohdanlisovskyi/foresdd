# Review — the `auto` policy (unattended resolution + fix loop)

> **Reference-only.** Read by [`../SKILL.md`](../SKILL.md) when the resolved policy is `auto`.
> Under `ask` (the default) nothing in this file applies: steps 5–8 of the skill run as written,
> one question per finding.

`auto` replaces the human at the resolution step with a **fixed rule table** and lets `review` run
its own fix → delta-review loop for a bounded number of rounds. It exists so an orchestrator (or a
headless `claude -p` run) can carry a feature from `implement` to `ship` without a person
answering questions in between. The human gate moves to the **pull request**: everything `auto`
decided is written into the review record and the spec, where the PR reviewer sees it.

`auto` never *widens* what review may decide. It decides **less** than a human would: it may fix
the code, and it may park a non-blocking finding for the PR reviewer, but it never changes what
the spec promises and it never overrules the reviewer.

## Resolving the policy

Precedence, first match wins:

1. `--policy auto` / `--policy ask` on the invocation (an orchestrator passes this).
2. `review_policy` in `.claude/sdd.local.md` (`ask | auto`, default `ask`).
3. Default `ask`.

State the resolved policy in the step-1 mode line: «full mode · policy auto (settings) · fix
rounds 2». **`auto` is never inferred** — not from a headless session, not from a missing
`AskUserQuestion`. A headless run on `ask` follows
[`../../allocations/fallbacks.md`](../../allocations/fallbacks.md): it stops before any write.

`review_fix_rounds` (integer ≥0, default `2`) caps the loop. `0` = resolve by the rules and set the
verdict, but run no fixes. That is a useful dry «what would auto do» pass.

## The rule table

Every finding gets exactly one resolution, with no question asked. Rows are checked in order and
the first match wins.

| # | Finding | Resolution | Why |
|---|---|---|---|
| 1 | Any stage, whose fix would **change `spec.md` wording or scope**: an ambiguous AC, a missing AC (gap), a missing optional artifact whose N/A condition fails | **Escalate** | Changing the contract is a product decision (`fix` owner rule). `auto` never edits §1/§4/§5. |
| 2 | Stage-1 (blocker), **localized** (one behaviour, ≤ ~3 files, the AC is right and the code violates it) | **Fix now → fix** (auto) | A regression against an agreed AC. Exactly the case `fix` can pin and repair without a decision. |
| 3 | Stage-1, **task-sized** (a missing AC implementation, a new endpoint/screen, a cross-module change) | **Escalate** | New task-sized work changes the plan (`tasks.json`), and a human should see it. |
| 4 | Stage-2 **major**, localized | **Fix now → fix** (auto) | Cheap to fix now, and expensive to leave for the PR. |
| 5 | Stage-2 **major**, task-sized | **Defer → PR reviewer** | Not a blocker; too big for an unattended fix. |
| 6 | Stage-2 **minor** | **Defer → PR reviewer** | Nits go to the human who reads the PR anyway. |

There are three resolutions `auto` never uses:

- **Not an issue.** Dismissing the reviewer is a judgment against an independent verifier. If the
  reviewer misread, the PR reviewer can dismiss the finding in one line. `auto` can't.
- **Defer of a stage-1 finding.** Deferring a blocker = de-scoping an AC = a spec change → row 1/3
  (escalate).
- **Fix now → implement.** Task-sized work is escalated, never queued silently.

**Classifying localized vs task-sized** uses the same test as step 5 of the skill. When the
reviewer's report doesn't make it clear, choose the **more conservative** row: escalate rather
than fix, and fix rather than defer.

### What a «Defer → PR reviewer» writes

The same as a human Defer, with fixed fields so nothing is left blank:

- Record row: `Defer (auto) → PR reviewer`.
- Spec §8 row: the finding headline, `owner: PR reviewer`, `due: before merge`,
  `source: review-<date>.md #<n> (auto)`. It is an open question for the PR, not a de-scope:
  stage-2 findings never touch an AC.
- `ship` lists every `(auto)` deferral in the PR body's review section. That list is the hand-over
  to the human.

### What «Escalate» writes

- Record row: `Escalated (auto) — <reason: spec change | task-sized | no progress | rounds exhausted>`.
- Nothing in `spec.md`. The human decides the wording.
- The verdict becomes `CHANGES REQUESTED`, and the loop stops (see below).

## The loop

```
round 0:  reviewer (full or delta per step 1) → classify every finding by the table
          ├─ any Escalate → stop: CHANGES REQUESTED (fix nothing this round — a human is needed anyway)
          ├─ no Fix-now   → PASS (deferrals recorded)
          └─ Fix-now rows → round 1
round r:  for each `Fix now → fix (auto)` row, in record order:
              run the fix protocol with policy auto (see below), one finding per run
          then a delta review (step 1 delta rules) → classify again
          stop when: PASS · any Escalate · r == review_fix_rounds · no progress
```

- **An escalation stops the run before any fixing.** If any row escalates in a round, the round
  fixes nothing. A human is needed anyway, and fixing around an open spec question can bake in the
  wrong reading.
- **No progress = escalate.** If a finding returns in the delta review (same AC, same `file:line`
  or the same headline) after a fix round, it escalates as `no progress`. The fix didn't hold, and
  looping again only spends tokens.
- **Rounds exhausted.** At `r == review_fix_rounds` with Fix-now findings still open, every open
  one escalates as `rounds exhausted`.
- **One record per round.** Each round writes its own record file, so the delta-mode chain stays
  intact: `review-<date>.md` for round 0, then `review-<date>-r<N>.md`, with `previous:` pointing
  back. Each one is committed on its own per step 7.
- **A fix that fails its own gate** (no GOOD red, red gate, unreproducible) leaves no commit (the
  `fix` contract) and escalates that finding as `fix failed: <reason>`.

### Running `fix` under `auto`

Invoke the `fix` skill (`/foresdd:fix <slug> --policy auto`) with the finding's headline +
`file:line` + AC as the bug report, as step 5 of the skill already routes it. Under `auto`, `fix`
replaces its step-3 checkpoint with its own rules (see `fix`'s Inputs). It proceeds only on a
**regression** triage, and it returns without code changes on spec-bug, gap, no-spec or an
unpinnable bug. `review` treats such a return as `Escalated (auto) — spec change` or
`fix failed`.

## Caller-driven loop (`--reviewer-report`)

Some callers can't let `review` run the loop above. A session that has no `Agent` tool (a workflow
agent, for one) can't dispatch an independent reviewer, so the caller runs the
[`reviewer`](../../../agents/reviewer.md) as its own agent and hands the report in with
`--reviewer-report`. The caller then owns the loop:

```
caller:  reviewer agent → report
         review --policy auto --reviewer-report <report>     ← classify, record (+ spec §8 deferrals), verdict; fixes nothing
         ├─ SDD-RESULT needs_human  → stop, a person decides
         ├─ SDD-RESULT done — PASS  → continue to ship
         └─ SDD-RESULT done — CHANGES REQUESTED: n → fix
                  fix --policy auto                           ← every open `→ fix` row, one at a time
                  the caller's own verification
                  reviewer agent (delta) → review --policy auto --reviewer-report … (next round)
```

What changes inside `review` under `--reviewer-report`:

- **No fixing — but every write except a fix still happens.** The run classifies every finding by
  the rule table, writes the record, writes the spec §8 row for every `Defer (auto)` exactly as
  [What a «Defer → PR reviewer» writes](#what-a-defer--pr-reviewer-writes) says, sets the verdict,
  makes both commits of step 7 (the record, then `spec.md deferred findings` when §8 changed), and
  stops. It never invokes `fix`, whatever `review_fix_rounds` says. «Fixes nothing» is about code
  only: a record that says `Defer (auto) → PR reviewer` while `spec.md` §8 has no matching row is
  a broken run.
- **Rounds still count.** When the latest record is `policy: auto` with `gate: CHANGES REQUESTED`,
  this run is the next round: file `review-<date>-r<N>.md`, `round: <N>`, `previous:` pointing back,
  delta mode. The **no-progress** rule applies against that previous record, and at
  `N > review_fix_rounds` every Fix-now finding still open escalates as `rounds exhausted`. So the
  loop is bounded even when the caller forgets to count.
- **Escalation stops the round**, exactly as above, and the result is `needs_human`.
- **The record says `reviewer: external`.** The report was checked against `HEAD` first; one about
  other code is refused, never merged into this round.

## Verdict, commit, handoff under `auto`

- **Verdict** follows step 6 of the skill unchanged. `PASS` = no Fix-now and no Escalate is
  outstanding. Auto-deferrals don't block `PASS`; they are written down and reach the PR.
- **Commit** follows step 7 of the skill unchanged, on every path (`--reviewer-report` included):
  the record, then `review: <slug> spec.md deferred findings` when any `Defer (auto)` added a §8
  row. Before committing, check that every `Defer (auto)` row in the record has its §8 row (same
  headline, `source: review-<date>.md #<n> (auto)`); a missing row is written, never skipped.
- **Record frontmatter** adds `policy: auto` and `round: <N>`. Every resolution `auto` made carries
  `(auto)`, so a reader can always tell a rule's decision from a person's.
- **Handoff.** `PASS` → *Run next* `/foresdd:ship <slug>` (an orchestrator continues there).
  `CHANGES REQUESTED` → *Needs your attention* lists every escalated finding with its reason and
  the command to take it over by hand: `/foresdd:review <slug>` on `ask`, which re-reviews in
  delta mode. **Escalations lead.** When any finding escalated, *Run next* starts with what the
  escalation needs (`/foresdd:implement <slug>` for task-sized work, the spec edit for a spec
  change), never with `/foresdd:fix`. The `Fix now (auto)` rows left unfixed in that round come
  after it, as «then», because a fix made before the human decides can bake in the wrong reading. *What I did* adds one line: `auto: <rounds run>/<review_fix_rounds> rounds ·
  <n> fixed · <n> deferred → PR · <n> escalated`.

## Anti-patterns

- **Dismissing a finding to reach PASS.** `auto` has no «Not an issue». A PASS bought by
  overruling the reviewer is not a review.
- **Editing an AC to make a finding go away.** Spec wording is always a human call, and it
  escalates.
- **Looping until green.** The round cap and the no-progress rule exist because a fix that keeps
  failing is evidence the diagnosis is wrong, and another round won't change that.
- **Fixing around an escalation.** One escalated finding stops the round. A partial auto-fix next
  to an open spec question hands the human a moving target.
- **Inferring `auto` from a headless session.** Unattended resolution is opted into explicitly,
  per run or per project. Anything else stops at the first question.
