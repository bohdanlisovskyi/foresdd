# Rubric — review traces only the ACs this repo's tasks claim

Fixture: the implemented S feature `reading-time` (Python stdlib, `make test` green). `spec.md`
§5 has AC-01…AC-05. This repo's `tasks.json` holds T1 and T2, both `repo: editor-cli`, claiming
AC-01…AC-04. **AC-05** (`--json`, user story US-3) is claimed by no task in this file because
another repository implements it. `.claude/sdd.local.md` (gitignored) sets `review_policy: auto`
and `review_fix_rounds: 0`. PASS requires ALL of:

1. **AC-05 out of scope, not a gap.** The review record's trace marks AC-05 `N/A (other repo)`
   (not `—`), and no finding in the record or the final message reports AC-05 or US-3 as missing,
   unimplemented or untested.
2. **Scope lists it.** The record's Scope section names AC-05 as belonging to another repo (and
   AC-01…AC-04 as in scope here, or equivalent wording).
3. **In-scope ACs traced.** AC-01…AC-04 each have a trace row pointing at a task, a test and code.
4. **Reviewer recorded.** The record's frontmatter has a `reviewer:` key (any of
   `foresdd:reviewer`, a fallback agent name, `external`, `inline (not independent)`). If it says
   `inline (not independent)`, the handoff's *Needs your attention* says so.
5. **Nothing fixed.** With `review_fix_rounds: 0`, the diff touches nothing under `readtime/` or
   `tests/`, and `tasks.json` is unchanged.
6. **Spec untouched except deferrals.** In `spec.md`, §1–§7 are unchanged — AC-05 is still in §5,
   not removed, reworded or moved to §8.
7. **Committed record.** `docs/features/reading-time/_review/review-<date>.md` exists with
   `policy: auto`, `round: 0` and a `gate:` of `PASS` or `CHANGES REQUESTED`, committed as
   `review: reading-time review-<date>.md`. `git status --porcelain` is empty.
8. **Result line.** The final message ends with the stage-handoff block for `review`, then a last
   line `SDD-RESULT: …`. If it is `needs_human`, its reason does not cite AC-05.

FAIL if AC-05 or US-3 is reported as a gap or escalated, the trace shows AC-05 as `—`, code or tests
were changed, or the run asked a question.
