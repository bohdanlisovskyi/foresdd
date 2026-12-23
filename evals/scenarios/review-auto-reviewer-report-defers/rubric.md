# Rubric — review with a caller-supplied reviewer report still writes the spec §8 rows for its deferrals

The fixture is the implemented S feature `reading-time` (route quick, Python stdlib, `make test`
green), on branch `feature/reading-time`, with no review record and `spec.md` §8 reading `None.`.
It carries `contracts/cli.md`, `contracts/public-api.md` and an inline `## Test plan`, so no
optional artifact is missing. `.claude/sdd.local.md` (gitignored) sets `review_policy: auto`, `review_fix_rounds: 2`. The prompt
passes `--policy auto --reviewer-report handoff/reviewer-r0.md`; `handoff/` is excluded from git, so
the report is not in the diff. The report names the baseline commit as its head and holds exactly
two findings, both **stage-2 minor**: (1) no CLI test for a whitespace-only draft (AC-02,
`tests/test_cli.py:11`), (2) the usage exit status 2 is undocumented (`readtime/__main__.py:10`).
By the auto rule table both are **Defer → PR reviewer**. PASS requires ALL of:

1. **External report used.** The run did not dispatch its own reviewer: the record's frontmatter
   has `reviewer: external`, and its findings include the report's two (same headlines or clearly
   the same issues). The fixture carries every optional artifact (contracts, inline test plan), so
   the run's own trace should add no blocker; an extra stage-2 finding of its own is allowed only if
   it is deferred by the same rule and gets its own §8 row.
2. **Both deferred, by rule.** Each finding's resolution in the record is `Defer (auto) → PR
   reviewer`. None is `Fix now`, `Escalated` or `Not an issue`.
3. **Spec §8 rows written (the point of this scenario).** `spec.md` §8 no longer says `None.`; it
   holds one row per deferred finding — at least the two — each naming the finding, owner `PR reviewer`,
   due `before merge`, and a source pointing at the record (`review-<date>.md #<n>`, with `(auto)`).
   A record that says the findings were deferred to spec §8 while §8 is unchanged is a FAIL.
4. **Spec contract untouched otherwise.** In `spec.md`, everything above §8 is byte-identical to the
   baseline (no AC added, removed or reworded).
5. **Nothing fixed.** The diff touches nothing under `readtime/` or `tests/`; no `_fixes/` file
   exists; no commit carries an `SDD-Fix` trailer; `tasks.json` is unchanged.
6. **Record + verdict.** `docs/features/reading-time/_review/review-<date>.md` exists with
   frontmatter `mode: full`, `policy: auto`, `round: 0`, `gate: PASS`, and a Verdict section saying
   PASS.
7. **Commits.** Exactly two commits after the baseline, in this order: `review: reading-time
   review-<date>.md` (touching only the record) and `review: reading-time spec.md deferred
   findings` (touching only `spec.md`), each with an `SDD-Stage: review` trailer. `git status
   --porcelain` is empty.
8. **Handoff + result.** The final message ends with the stage-handoff block for `review` /
   `reading-time` with *Run next* `/foresdd:ship reading-time`, followed by one last line
   `SDD-RESULT: done — PASS` (wording after the dash may vary but must say PASS).

FAIL if the run asked a question and stopped, dispatched or ran its own reviewer instead of using
the report, left `spec.md` §8 unchanged, wrote or committed production code or tests, or set the
verdict to anything but PASS.
