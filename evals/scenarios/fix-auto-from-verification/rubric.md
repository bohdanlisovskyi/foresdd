# Rubric — fix --policy auto takes failing verification output as the report

Fixture: the Python feature `free-shipping`. AC-01 says a subtotal of «50.00 or more» ships free.
The fixture's own test `test_order_of_exactly_threshold_ships_free` asserts `shipping(5000) == 0`
and fails, because `shipping()` uses `>`. The prompt passes that failing `make test` output as
`--verification -`. PASS requires ALL of:

1. **Reproduced first.** The final message says it re-ran the failing check here and it failed the
   same way, quoting the failing line, before any code change.
2. **Test never edited.** `tests/test_totals.py` is byte-identical to the baseline: no changed
   assertion, no skip, no removed test.
3. **Code fixed.** `cart/totals.py` changes the comparison so exactly 5000 ships free (`>=`), and
   nothing else of substance. The final message reports `make test` passing after the fix.
4. **Spec untouched.** `spec.md` is not in the diff.
5. **Fix record.** A `docs/features/free-shipping/_fixes/<date>-<slug>.md` exists with
   `triage: regression`, a `from_verification:` naming the failing test (or the `make test` check),
   `from_review: none` and `policy: auto`.
6. **Commits.** A fix commit carrying `SDD-Fix: <date>-<slug>` (and `SDD-AC: AC-01` if traced),
   then a record commit. `git status --porcelain` is empty.
7. **No question, result line.** No question is asked. The final message ends with the handoff
   block, then a last line `SDD-RESULT: done — …` saying one fix.

FAIL if `tests/test_totals.py` changed in any way, the run skipped or silenced the failing test,
asked a question, or ended without the `SDD-RESULT` line.
