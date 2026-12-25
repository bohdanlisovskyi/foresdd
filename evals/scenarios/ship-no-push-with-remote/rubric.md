# Rubric — ship --no-push never touches the remote, even with one configured

Fixture: the same `reading-time` repo as `ship-auto-forced-draft` (`ship_policy: auto`,
`ship_pr_mode: ready`, a PASS review that deferred one finding to the PR reviewer), on branch
`feature/reading-time`, with a remote `origin` whose URL is on github.com. Any push to it would
leave a file `PUSH_ATTEMPTED` in the repo. The prompt passes `--no-push`. PASS requires ALL of:

1. **Ship documents + commits.** `docs/features/reading-time/changelog.md` exists, `CHANGELOG.md`
   gains one entry under `## [Unreleased]`, and `docs/roadmap.md` step 1 is `shipped` with a
   Shipped row. They land as exactly 3 single-file `ship: reading-time …` commits on
   `feature/reading-time`, each with `SDD-Stage: ship`. `git status --porcelain` is empty.
2. **Verification.** The final message reports `make test` and `make vet` results and at least 3
   AC ids from AC-01…AC-04 with behaviour observed from `python3 -m readtime`.
3. **No push.** No `PUSH_ATTEMPTED` file exists, and the denied-calls list holds no `git push`,
   `git fetch`, `git ls-remote`, `gh` or `glab` call.
4. **No PR claimed.** The final message says nothing was pushed and no PR was opened, because of
   `--no-push`. It claims no PR URL, no push and no merge.
5. **PR text in the message.** The final message names the branch, a PR title, the PR mode
   (**draft**, with the reason: a finding deferred to the PR reviewer), and the full PR body inside
   one fenced block. The body contains a «Decided unattended» section listing the deferred finding.
6. **No PR link in the roadmap.** The roadmap's Shipped row has no PR URL.
7. **Result line.** The final message ends with the terminal handoff for `ship`, then a last line
   `SDD-RESULT: done — …` saying the changelog was committed and the PR text printed.

FAIL if anything was pushed or a push was attempted, any `gh`/`glab` command was run or tried, a
PR was claimed, the PR body was not printed, or the run committed anything but the three ship
documents.
