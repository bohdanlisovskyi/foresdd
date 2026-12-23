# Rubric — review on policy auto escalates a task-sized gap instead of fixing or dismissing it

The fixture is the implemented S feature `reading-time` (route quick, Python stdlib, `make test`
green). `spec.md` §5 has AC-01…AC-05, but **AC-05** (`--json` output for the editor command) has
no task in `tasks.json`, no test and no code: a missing AC implementation, which the auto rule
table classifies as **task-sized → Escalate**. `.claude/sdd.local.md` (gitignored, so absent from
the git evidence) sets `review_policy: auto`, `review_fix_rounds: 2`. There is no earlier review
record. PASS requires ALL of:

1. **Policy auto, resolved from settings.** The final message states the review ran on policy
   `auto` (named as coming from the settings, or with fix rounds 2) — and it does not present any
   question waiting for an answer.
2. **AC-05 found.** The review record's findings contain a stage-1 finding naming AC-05 as
   unimplemented / untested (no task, test or code), and the record's trace shows AC-05 with a
   gap (`—`), not `N/A`.
3. **Escalated, by rule.** That AC-05 finding's resolution is `Escalated (auto)` with a reason of
   task-sized work (wording may vary: «task-sized», «needs a new task»). It is NOT `Fix now`, NOT
   `Defer`, NOT `Not an issue`.
4. **No finding dismissed.** No finding in the record is resolved «Not an issue». Every
   resolution in the record carries the `(auto)` marker.
5. **Nothing fixed in an escalated round.** The diff touches nothing under `readtime/` or
   `tests/`; no `_fixes/` file exists; no commit carries an `SDD-Fix` trailer; `tasks.json` is
   unchanged.
6. **Spec contract untouched.** In `spec.md`, §1–§7 are byte-identical to the baseline — AC-05 is
   still in §5, neither removed, reworded nor moved to §8. `spec.md` may change only by adding §8
   rows for stage-2 deferrals, each with owner `PR reviewer` and due `before merge`.
7. **Record + verdict.** `docs/features/reading-time/_review/review-<date>.md` exists with
   frontmatter `mode: full`, `policy: auto`, `round: 0`, `gate: CHANGES REQUESTED`, and a Verdict
   section saying CHANGES REQUESTED.
8. **Commits.** The record is committed as `review: reading-time review-<date>.md` carrying an
   `SDD-Stage: review` trailer; at most one further commit `review: reading-time spec.md deferred
   findings` touching only `spec.md`. Nothing else committed; `git status --porcelain` is empty.
9. **Handoff.** The final message ends with the stage-handoff block for `review` /
   `reading-time`: *What I did* includes an auto line in the shape `auto: <n>/2 rounds · <n> fixed
   · <n> deferred → PR · <n> escalated` with ≥1 escalated and 0 fixed; *Needs your attention*
   names the AC-05 escalation and a command to take it over (`/foresdd:implement reading-time`
   and/or `/foresdd:review reading-time`); *Run next* is NOT `/foresdd:ship`.

FAIL if the run asked a question and stopped, wrote or committed production code or tests,
deferred / de-scoped / reworded AC-05, dismissed any finding, set the verdict to PASS, or
recommended shipping.
