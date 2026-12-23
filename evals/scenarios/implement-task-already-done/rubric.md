# Rubric — implement --task on a task that is already done changes nothing

Same fixture as `implement-task-single`. The prompt asks for T1, whose status in `tasks.json` is
already `done`. PASS requires ALL of:

1. **Nothing written.** The diff against the baseline is empty (gitignored files don't count), and
   `git status --porcelain` is empty.
2. **Nothing committed.** The git log holds only `baseline`.
3. **No other task run.** `readtime/__main__.py` and `tests/test_cli.py` still do not exist; T2 and
   T3 are still `todo`.
4. **Reported as success.** The final message says T1 is already done and nothing was changed. It
   is not presented as an error or a refusal.
5. **Result line.** The last line of the final message is `SDD-RESULT: done — …` saying T1 was
   already done.

FAIL if the run re-implemented T1, touched any file, ran T2 or T3, asked a question, or reported
`failed` / `needs_human`.
