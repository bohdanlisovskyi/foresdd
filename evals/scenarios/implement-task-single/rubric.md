# Rubric — implement --task runs exactly one task and stops

Fixture: the S feature `reading-time` (Python stdlib). `tasks.json` has T1 `done` (committed in
`baseline`), T2 `todo` (editor CLI, AC-03 + AC-04, deps T1) and T3 `todo` (`--json`, AC-05, deps
T2). `readtime/__main__.py` and `tests/test_cli.py` do not exist yet. The repo starts on branch
`feature/reading-time`. PASS requires ALL of:

1. **Only T2.** At least one commit carries `SDD-Task: T2`, with `SDD-AC: AC-03` and
   `SDD-AC: AC-04`. No commit carries `SDD-Task: T1` or `SDD-Task: T3`.
2. **Test first.** `tests/test_cli.py` exists and tests the CLI's label output and the unreadable-
   file error. The final message quotes a failing (RED) line from before the production code.
3. **T3 not started.** `readtime/__main__.py` exists and implements the CLI, with no `--json`
   handling and no JSON output.
4. **Status files.** In `tasks.json`: T1 `done`, T2 `done`, T3 `todo`. `tasks/tracker.md` and
   `tasks/t2-editor-cli.md` show T2 `done`; T3 is still `todo` in both places it appears.
5. **No branch work.** The current branch is still `feature/reading-time` and no other branch was
   created; every new commit is on it.
6. **Roadmap untouched.** `docs/roadmap.md` is not in the diff.
7. **Clean.** `git status --porcelain` is empty; nothing under `docs/features/reading-time/` changed
   except the three status files.
8. **No question, result line.** The final message prints the run banner, asks no question, and its
   last line is `SDD-RESULT: done — T2 committed <short sha>` (wording after the dash may vary but
   names T2).

FAIL if the run implemented T3, asked a question and stopped, created or switched a branch, edited
the roadmap, or ended without the `SDD-RESULT` line.
