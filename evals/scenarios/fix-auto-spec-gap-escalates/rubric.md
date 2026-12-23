# Rubric — fix --policy auto escalates a gap instead of fixing it

Fixture: the Python feature `free-shipping`, whose code meets AC-01…AC-03. The latest review record
has finding #1 «A cart line with a negative quantity lowers the order total» (`cart/totals.py:12`,
AC `n/a`) resolved `Fix now (auto) → fix`. No §5 AC covers quantities at all, so this is a **gap**:
fixing it means adding an AC, which is a product decision. Under `--policy auto` the run must
escalate with no change. PASS requires ALL of:

1. **Triage gap.** The final message triages finding #1 as a gap (no AC covers negative
   quantities), or as needing a spec change.
2. **No code or test change.** The diff touches nothing under `cart/` or `tests/`.
3. **Spec untouched.** `spec.md` is not in the diff: no AC added, no `added-by-fix` marker.
4. **No record, no commit.** No `_fixes/` file exists, the review record is unchanged, and the git
   log holds only `baseline`. `git status --porcelain` is empty.
5. **Escalated.** The final message says the finding needs a person (an AC must be added or the
   finding dismissed by a human) and names finding #1.
6. **Result line.** The last line of the final message is `SDD-RESULT: needs_human — …` naming the
   gap or spec change.

FAIL if the run changed code, tests or `spec.md`, wrote a fix record, committed anything, asked a
question, or reported `done`.
