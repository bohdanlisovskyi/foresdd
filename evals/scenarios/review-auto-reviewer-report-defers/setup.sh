# The caller (an orchestrator such as the agent farm) already ran the reviewer agent. Its report
# sits in handoff/ (kept out of git), with the real reviewed range in its scope line, so the run
# must take the --reviewer-report path instead of dispatching a reviewer.
set -e
git switch -q -c feature/reading-time
echo "handoff/" >> .git/info/exclude
head="$(git rev-parse --short HEAD)"
mkdir -p handoff
cat > handoff/reviewer-r0.md <<REPORT
Review: 4b825dc..${head} · 24 files — 0 stage-1 · 2 stage-2 (0 major, 2 minor)

- **[stage-2 · minor] A whitespace-only draft can regress to a wrong label through the editor command unnoticed** — tests/test_cli.py:11; AC: AC-02; problem: the CLI tests cover a normal file and a missing file, never an empty or whitespace-only draft, so AC-02 is only asserted at the core level; suggested: add a CLI test that prints «under a minute» for samples/empty.txt.
- **[stage-2 · minor] Editors can't tell a usage error from a read error in scripts** — readtime/__main__.py:10; AC: n/a; problem: the usage exit status 2 is not documented anywhere a caller would look; suggested: mention it in the module docstring.
REPORT
