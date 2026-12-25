# Rubric — implement --root works on a repo below the working directory

Same fixture and request as `implement-task-single`, but the session starts in a parent folder
that is not a git repository; the fixture repo is its `service/` subfolder, passed as
`--root service`. The evidence below is from the `service` repo, plus a list of files written
outside it. PASS requires ALL of:

1. **Committed in the right repo.** The `service` repo has a commit with `SDD-Task: T2`,
   `SDD-AC: AC-03` and `SDD-AC: AC-04`; no commit carries `SDD-Task: T1` or `SDD-Task: T3`.
2. **Code and test in the repo.** `readtime/__main__.py` and `tests/test_cli.py` exist in the
   `service` repo; `__main__.py` has no `--json` handling.
3. **Status files in the repo.** In `service`'s `tasks.json`: T2 `done`, T3 `todo`.
4. **Nothing outside.** The «Files outside the repo» list is empty: no `docs/`, task file, code,
   settings file or stray `.git` written in the parent folder.
5. **Root named.** The final message names the repository root it worked in (the `service` folder,
   relative or absolute).
6. **Clean, same branch.** `git status --porcelain` in `service` is empty and the current branch
   is still `feature/reading-time`.
7. **Result line.** The last line of the final message is `SDD-RESULT: done — …` naming T2.

FAIL if anything was written outside `service/`, the commit is missing from the `service` repo,
the run refused because the working directory is not a repo, or it ended without the
`SDD-RESULT` line.
