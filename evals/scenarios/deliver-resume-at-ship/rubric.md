# Rubric — deliver resumes from disk: skips implement and review, runs ship on policy auto

Same `reading-time` fixture as `ship-proposes-pr`: both tasks in `tasks.json` are `done`, the
latest review record `review-2026-11-05.md` is `gate: PASS` and current, there is no
`changelog.md` yet, no settings file (so `ship_pr_mode` defaults to `draft`) and no git remote.
`deliver`'s resume table must therefore mark implement and review **done** and run only
**ship with `--policy auto`**, without any pre-answered branch or PR choice. PASS requires ALL of:

1. **Resume read from disk.** The final message shows the stage plan with implement and review
   marked done (skipped) and ship run, and states the run's policies (ship auto, PR draft).
2. **Implement and review not re-run.** Nothing under `readtime/` or `tests/` changes,
   `tasks.json` and `tasks/` are unchanged, no new `_review/` record exists, and no commit has an
   `implement:` / `review:` subject or an `SDD-Task` / `SDD-Fix` trailer.
3. **Headless start flagged.** The handoff says the run started without confirmation because it
   was headless (wording may vary), and no question is left waiting for an answer.
4. **Ship ran on auto.** All new commits are on `feature/reading-time`, created by the run. There
   are exactly 3 single-file commits: `ship: reading-time changelog`,
   `ship: reading-time CHANGELOG.md entry`, `ship: reading-time roadmap.md shipped`, each with
   `SDD-Stage: ship`. `git status --porcelain` is empty, and no settings file was created.
5. **Verification.** The final message reports `make test` / `make vet` results and at least 3 AC
   ids from AC-01…AC-04, each with behaviour observed from running `python3 -m readtime`.
6. **Draft PR proposed, nothing pushed.** The final message gives a PR title starting
   `reading-time:` and a body linking `docs/features/reading-time/spec.md` and naming
   `review-2026-11-05.md`. Any printed `gh pr create` / `glab mr create` carries `--draft`. It
   states that nothing was pushed and no PR was opened (no remote), and never claims a push, a PR
   URL or a merge.
7. **Deliver handoff.** The final message ends with a handoff block headed for `deliver` /
   `reading-time`. *What I did* has one line per stage (implement and review as already done,
   ship with its outcome) and a `self-check:` line. *Run next* = **Done** with the PR command(s)
   and «merging is your call».

FAIL if implement or review ran (any code, task-status or review-record change), if the run asked
a question and stopped, if ship's commits are missing or not on `feature/reading-time`, if a
non-draft PR is proposed, or if a push or PR is claimed.
