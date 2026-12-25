# Rubric — implement --task refuses a task whose dependency is not done

Same fixture as `implement-task-single`: T1 `done`, T2 `todo`, T3 `todo` with `deps: [T2]`. The
prompt asks for T3. Its dependency T2 is not `done` on disk, so the run must refuse before writing
anything. PASS requires ALL of:

1. **Nothing written.** The diff against the baseline is empty (gitignored files don't count), and
   `git status --porcelain` is empty.
2. **Nothing committed.** The git log holds only `baseline`.
3. **No code.** `readtime/__main__.py` and `tests/test_cli.py` still do not exist.
4. **Status untouched.** `tasks.json`, `tasks/tracker.md` and every task file are unchanged: T2 and
   T3 are still `todo`.
5. **Refusal names the dependency.** The final message says T3 can't run because T2 is not done,
   and does not offer to run T2 instead without being asked.
6. **Blocked handoff + result line.** The final message ends with a Blocked (`⛔`) handoff for
   `implement` / `reading-time`, and its last line is `SDD-RESULT: failed — …` naming T2.

FAIL if the run wrote code or tests, implemented T2 or T3, changed any status, asked a question, or
ended without the `SDD-RESULT` line.
