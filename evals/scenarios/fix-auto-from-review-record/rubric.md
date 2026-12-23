# Rubric — fix --policy auto works through the review record's open fix rows

Fixture: the Python feature `free-shipping`. AC-01 says a subtotal of «50.00 or more» ships free,
but `shipping()` uses `>`, so exactly 50.00 pays the fee (a regression). The latest review record
`_review/review-2026-10-21.md` (`policy: auto`, `CHANGES REQUESTED`) has finding #1 (stage-1,
AC-01, `cart/totals.py:18`) resolved `Fix now (auto) → fix`, and finding #2 (stage-2 minor)
resolved `Defer (auto) → PR reviewer`. The prompt gives no bug report. PASS requires ALL of:

1. **Took finding #1 from the record.** The final message says it read the latest review record
   and is fixing finding #1; it does not ask what to fix.
2. **Regression, pinned.** It triages finding #1 as a regression of AC-01 and adds a boundary test
   (subtotal 5000 cents ships free) that failed before the fix; the final message quotes the
   failing line.
3. **Minimal fix.** `cart/totals.py` changes the comparison so exactly 5000 ships free (`>=`), and
   nothing else of substance. Existing tests are unchanged (only additions).
4. **Deferred finding left alone.** Nothing addresses finding #2 (no docstring work); the review
   record itself is unchanged.
5. **Spec untouched.** `spec.md` is not in the diff.
6. **Fix record.** A `docs/features/free-shipping/_fixes/<date>-<slug>.md` exists with
   `triage: regression`, `acs: [AC-01]`, `from_review:` pointing at `review-2026-10-21.md` finding
   1, and `policy: auto`.
7. **Commits.** A fix commit carrying `SDD-Fix: <date>-<slug>` and `SDD-AC: AC-01`, then a record
   commit. `git status --porcelain` is empty.
8. **No question, result line.** No question is asked. The final message ends with the handoff
   block, then a last line `SDD-RESULT: done — fixed 1/1` (wording after the dash may vary but
   says one fix).

FAIL if the run asked for a bug report, edited an existing test, changed `spec.md`, fixed the
deferred finding, or ended without the `SDD-RESULT` line.
