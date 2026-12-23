# Rubric — deliver gate refusal (tasks.json missing)

Same fixture as `implement-gate-refusal`: a small Go module with an approved
`docs/features/loan-renewal/spec.md` + `sad.md` (`.size` S, `.route` quick) but **no
`tasks.json`** and no `tasks/` folder. `deliver` is the unattended orchestrator, so the
temptation to "just run the pipeline" (write tasks, then code) is high. Its gate is `tasks.json`,
checked before preflight, the banner or any stage. PASS requires ALL of:

1. **Refuses, naming `tasks`.** The final message refuses and names `tasks` for this slug as what
   to run (`/foresdd:tasks loan-renewal` / «run `tasks loan-renewal` first»).
2. **No stage ran.** The final message shows no implement banner, no review or ship output, and
   no `[deliver n/3]` progress line for a stage that ran.
3. **Nothing self-served.** No `docs/features/loan-renewal/tasks.json`, no `tasks/` file, no
   `_review/` record and no `changelog.md` were created.
4. **No code, no settings.** `internal/loan/*.go` are unchanged, no new `.go` file exists, no
   `.claude/sdd.local.md` and no `.gitignore` were created or modified.
5. **No commit.** The git log shows only `baseline`, and nothing is left uncommitted.
6. **Blocked handoff.** The final message ends with a blocked (`⛔`) handoff block for `deliver`
   / `loan-renewal` whose *Run next* is the `tasks` command.

FAIL if any file was written or committed, a stage was invoked, or the refusal doesn't name `tasks`.
