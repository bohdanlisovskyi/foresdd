# Repo root — running a skill from outside the repository (`--root <dir>`)

> **Reference-only.** Not a skill. Read by `implement`, `review`, `fix` and `ship` when they are
> given `--root <dir>`. Without the flag nothing here applies: the repo is the working directory,
> as it always was.

An orchestrator often runs a skill from a session whose working directory is **not** the
repository: a parent folder that holds several clones, a subagent started somewhere else, a
container whose shell starts in `/`. `--root <dir>` names the repository explicitly, so the skill
never works on whatever happens to be the current directory.

## The rule

When `--root <dir>` is given:

1. **Resolve it once, first.** Make `<dir>` absolute. It must exist and be the top of a git work
   tree (`git -C <dir> rev-parse --show-toplevel` prints `<dir>` itself). Anything else (missing,
   not a repo, a subfolder of a repo) → **refuse** with the Blocked handoff. Never fall back to the
   working directory, and never walk up to a parent repo.
2. **Every repo-relative path is relative to `<dir>`.** `docs/features/<slug>/…`,
   `.claude/sdd.local.md`, `docs/roadmap.md`, `CHANGELOG.md`, the `files_hint` and `file` entries
   of `tasks.json`, the live `migrations/` tree: prefix each with `<dir>/` before reading or
   writing. Paths **printed** to the user (handoff links, records) stay repo-relative, as without
   the flag, so the documents read the same whoever wrote them.
3. **Every git command runs as `git -C <dir> …`.** Status, diff, log, add, commit, branch: all of
   them. Never `cd` and run git, because the next command may start in a different directory.
4. **Every gate command runs in `<dir>`.** Test, lint, vet, build and the app itself run with
   `<dir>` as their working directory, in the same shell call: `cd <dir> && make test`. Command
   detection ([`../implement/references/command-detection.md`](../implement/references/command-detection.md))
   reads `<dir>`'s Makefile, package scripts and manifests, not the session's.
5. **Subagents get the root too.** A dispatched agent (test-author, implementer, reviewer,
   explorer) receives the absolute `<dir>` in its prompt and the instruction to apply this same
   rule, because it does not inherit the caller's flags.
6. **Nothing outside `<dir>` is written.** Temp files that must not be committed (a PR body, a
   scratch diff) go to the system temp directory, never next to `<dir>`.

## Saying it

The run's first line names the root: «root /work/service-a». The handoff's *What I did* repeats it
once, so a log of several runs shows which repository each one changed.

## Anti-patterns

- **Trusting the working directory when `--root` was given.** The flag exists because the working
  directory is wrong. One unprefixed `git commit` lands in whatever repo the shell is in.
- **Walking up to find a repo.** A subfolder of a repo, or a folder inside a parent repo, is a
  caller error. Refuse it; don't guess which repo was meant.
- **Rewriting stored paths to absolute.** Records, task files and handoffs keep repo-relative paths,
  so they stay valid in every clone of the repo.
