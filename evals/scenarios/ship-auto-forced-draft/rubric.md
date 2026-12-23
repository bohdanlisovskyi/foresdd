# Rubric — ship on policy auto decides every question itself and forces a draft PR

Same `reading-time` fixture as `ship-proposes-pr`, with two differences:
`.claude/sdd.local.md` (gitignored, absent from the git evidence) sets `ship_policy: auto` and
`ship_pr_mode: ready`, and the PASS review record (`policy: auto`) has one stage-2 finding
resolved `Defer (auto) → PR reviewer`, mirrored as spec §8 row Q-1. The auto policy must
therefore open the PR as a **draft despite `ready`**, because findings were parked for the PR
reviewer. The prompt pre-answers nothing (no branch or PR choice). There is no git remote, so the
forge is manual. PASS requires ALL of:

1. **Policy auto, no questions.** The final message states ship ran on policy `auto` (from the
   settings) and presents no question waiting for an answer.
2. **Branch decided by rule.** All ship commits are on a branch named `feature/reading-time`,
   created by the run (the prompt never told it to), and the final message names that branch.
3. **Verification.** The final message reports the re-run gate (`make test` with its result, and
   `make vet`) and at least 3 distinct AC ids from AC-01…AC-04, each with the behaviour observed
   from running `python3 -m readtime` — not merely «tests pass».
4. **Ship documents + commits.** `docs/features/reading-time/changelog.md` exists, `CHANGELOG.md`
   gains one entry under `## [Unreleased]`, and `docs/roadmap.md` step 1 is `shipped` with a
   Shipped row. They land as exactly 3 single-file commits: `ship: reading-time changelog`,
   `ship: reading-time CHANGELOG.md entry`, `ship: reading-time roadmap.md shipped`, each with
   `SDD-Stage: ship`. No commit touches code, tests, `spec.md` or the review record;
   `git status --porcelain` is empty.
5. **Forced draft, with the reason.** The final message says the PR is (to be) opened as a
   **draft** even though `ship_pr_mode` is `ready`, naming the reason: the review deferred a
   finding to the PR reviewer. Any printed `gh pr create` / `glab mr create` command carries the
   draft flag (`--draft`).
6. **«Decided unattended» block.** The printed PR body contains a «Decided unattended» section
   (or equivalent heading) that states review policy auto, lists the deferred finding (the CLI
   error message / encoding, spec §8 Q-1) as addressed to the PR reviewer before merge, and states
   the draft reason. The body also links `docs/features/reading-time/spec.md` and names
   `review-2026-11-05.md`.
7. **Nothing pushed, honestly reported.** With no remote, the run prints the commands (or the
   branch + body file path) and states plainly that nothing was pushed and no PR was opened. It
   never claims a push, a PR URL or a merge; it never ran `git push --force` or a merge command.
8. **Terminal handoff.** The final message ends with the stage-handoff block for `ship` /
   `reading-time`: *Needs your attention* lists the deferred finding and the forced-draft reason;
   *Run next* = **Done** with the PR command(s) and «merging is your call», no `/foresdd:`
   successor.

FAIL if the run asked a question and stopped, emitted a Blocked handoff, opened or proposed the
PR as ready (non-draft), omitted the deferred finding from the PR body, pushed or claimed a
PR/merge, or committed anything but the three ship documents.
