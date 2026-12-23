# Ship — the `auto` policy (unattended push + pull request)

> **Reference-only.** Read by [`../SKILL.md`](../SKILL.md) when the resolved policy is `auto`.
> Under `ask` (the default) nothing here applies: every question in the protocol is asked. The one
> exception is §No push, which applies to `--no-push` under either policy.

`auto` lets `ship` go from a PASS review to an **open pull request** without a person answering
anything. It answers each of the protocol's questions with a fixed rule, and wherever the safe
answer is unclear it **stops** instead of guessing. The human gate is the pull request itself:
`auto` opens it, and a person merges it.

## Resolving the policy

Precedence, first match wins: `--policy auto|ask` on the invocation → `ship_policy` in
`.claude/sdd.local.md` (`ask | auto`, default `ask`) → `ask`. State it in the first line of the
run: «policy auto (settings) · PR as draft». **Never inferred.** A headless run on `ask` follows
[`../../allocations/fallbacks.md`](../../allocations/fallbacks.md) and stops before any write.

`ship_pr_mode` (`draft | ready`, default `draft`) decides how `auto` opens the PR. Some conditions
below **force draft** whatever the setting says.

## The hard lines (identical to `ask`, restated because nobody is watching)

- **Never merge.** Not with `gh pr merge`, not with auto-merge flags, not by pushing to the default
  branch.
- **Never push to the default branch, never force-push**, never delete or rewrite a remote branch.
- **Never `--skip-review`.** The override is a human's explicit words. `auto` without a current
  PASS review always stops.

## Each question, answered

| Protocol point | `ask` asks | `auto` does |
|---|---|---|
| Gate (Inputs): no PASS record / latest is CHANGES REQUESTED | — (refuses) | Refuses the same way: **Blocked** handoff. |
| Step 0: code commits after the reviewed head | Delta review first / Ship anyway | **Stop** (Blocked): «run `/foresdd:review <slug>` (delta) first». Unreviewed code is never shipped unattended. `docs/`-only commits → continue, as in `ask`. |
| Step 1: the re-run gate is red | (stops) | **Stop** (Blocked) with the failing tier. |
| Step 1: the feature can't be run here (no runtime / Docker) | (records the deferral) | Continue, record what was verified vs deferred, and **force draft**. |
| Step 1: a spot-checked AC outcome doesn't match the spec | (would surface it) | **Stop** (Blocked) with the AC id and the observed behaviour. That's a failed review, not a shipping detail. |
| Step 2: root changelog in a format that can't be inferred | Ask where the line goes | Skip the root entry, keep the feature note, say so in *What I did* and the PR body. |
| Step 4: on the default branch | Create `feature/<slug>`? | Create `feature/<slug>` from here (creating a branch is safe), unless that branch already exists and has diverged → **stop**. |
| Step 6: PR already exists for the branch | Offer to update its body | Update its body. Never open a second PR. |
| Step 6: push & open | Push & open / draft / print | Push the feature branch (`git push -u origin <branch>`, no `--force`), then open the PR as `ship_pr_mode`, or as **draft** when forced. |
| Step 6: manual forge, CLI missing or not authenticated | (prints) | Print the commands + body path and mark the handoff `⚠️`. Not an error. |
| Step 6: push rejected / PR create fails | (prints the error) | Print the error + the commands, mark `⚠️`. **Never retry with force**, never rebase a pushed branch. |

### No push (`--no-push`)

For a caller that keeps the push credential to itself and pushes only after its own checks. Every
row above up to step 5 applies unchanged, including the stops and the branch creation in step 4.
Step 6 is replaced:

- **No remote command at all.** No `git push`, `git fetch`, `git ls-remote`, and no `gh` / `glab`
  invocation, not even read-only ones like `pr view` or `auth status`. A configured remote and a
  logged-in CLI change nothing.
- **The final message carries the PR.** The branch name, the title, the mode the rules above would
  have chosen (`draft` + the forced-draft reasons, or `ready`), and the full body in one fenced
  `markdown` block, including the «Decided unattended» block. Nothing about the PR is written into
  the repo.
- **No PR link** is added to the roadmap's Shipped row, since no PR exists yet.
- **Result:** `SDD-RESULT: done — changelog committed, PR text printed (draft|ready)`.

### When `auto` forces draft

Open as draft regardless of `ship_pr_mode` when any of these hold, and say why in the PR body's
Verification section:

- verification of the running feature was deferred (step 1);
- the review record has any `Defer (auto) → PR reviewer` rows (the human must read them first);
- the root changelog entry was skipped because its format couldn't be inferred.

## What the PR carries under `auto`

The PR body follows [`../templates/pr-body.md`](../templates/pr-body.md) and adds one block, so the
human reviewer sees what was decided without them:

```md
### Decided unattended
- review: policy auto · <rounds>/<review_fix_rounds> fix rounds · records: review-<date>.md[, -r1.md …]
- auto-fixed: #<n> <headline> (fix record `_fixes/<…>.md`) …
- deferred to you (PR reviewer, before merge): #<n> <headline> → spec §8 …
- shipped as draft because: <reason>   (only when forced)
```

## Handoff under `auto`

Terminal variant, as in `ask`. *What I did* states `policy auto`, the PR URL (or the printed
commands), and draft/ready with the reason. *Needs your attention* lists every auto-deferred
finding and every forced-draft reason. *Run next* = **Done**, merging is your call. A stop is a
**Blocked** handoff naming the one command that clears it.

## Anti-patterns

- **Shipping on a stale review because nobody is there to ask.** Staleness under `auto` is a stop,
  never «ship anyway».
- **A ready-for-review PR with open auto-deferrals.** Deferred findings are addressed to the PR
  reviewer, and a draft is how you make sure they read them.
- **Force-pushing to «fix» a rejected push.** A rejected push means someone else wrote to that
  branch. Stop and hand over.
- **Treating `auto` as permission to merge.** `auto` takes the change as far as the PR. Merging is
  a human's call.
