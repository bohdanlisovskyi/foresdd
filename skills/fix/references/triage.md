# Fix triage — tracing a symptom to the spec

> Step-2 detail for [`../SKILL.md`](../SKILL.md). The spine states the three outcomes; this file
> holds the mechanics: how to find the owning feature, the decision table, the `added-by-fix`
> marker, no-spec mode, and the recurrence check.

## Finding the owning feature

1. Extract the **domain nouns** from the reproduction statement («doing X, expected Y, got Z») —
   the entities and actions, not the technical symptoms (`discount`, `apply`, `order`; not
   `duplicate row`, `500`).
2. Grep `docs/features/*/spec.md` for those terms; rank candidate slugs by hit count, §4/§5 hits
   weighing more than §1 prose.
3. One clear winner → proceed. Several plausible owners (or zero hits but `docs/features/` is
   non-empty) → confirm with **one** `AskUserQuestion` listing the candidates (phrasing per
   [`../../allocations/style.md`](../../allocations/style.md)) — never guess a slug silently.
4. **Recurrence check (before triage):** grep the candidate slug's `_fixes/*.md` for the same
   symptom terms. A match means this bug (or its sibling) was fixed before — read that record
   first. The new record links the old one, and the right move is usually to **strengthen the
   old pinning test** (it let the regression through), not to write a parallel one.

**From a review finding** (`review` → *Fix now → fix*): the slug and the AC come with the
finding — skip steps 1–3 above and start the decision table at row 2 with the cited AC. Step 4
(the recurrence check) still runs.

## The decision table (ask in order)

| # | Question | Yes → | No → |
|---|---|---|---|
| 1 | Does a §5 AC describe the expected behaviour the reproduction names? | → 2 | **(c) Gap** |
| 2 | Does the observed behaviour violate that AC **as written**? | → 3 | re-check the slug/AC — the bug may belong elsewhere, or it's not a bug |
| 3 | Could a reasonable implementer read the AC and still produce the observed behaviour (ambiguous wording, undefined edge, missing bound)? | **(b) Spec-bug** | **(a) Regression** |

Question 3 is the load-bearing one: it separates «the code drifted from a clear contract»
(regression — fix code only) from «the contract permitted the bug» (spec-bug — fix the wording
too, or the next implementation reintroduces the bug legally).

## What each branch changes

| Branch | Code | Spec | Record's «Spec patch» section |
|---|---|---|---|
| (a) Regression | RED → GREEN fix | nothing — AC re-verified | «none — spec was right; AC-NN re-verified» |
| (b) Spec-bug | RED → GREEN fix (against the **corrected** reading) | AC wording patched, before → after shown to the user | the before/after wording |
| (c) Gap | RED → GREEN fix | new AC appended to §5 with the marker | the new AC text |
| No-spec | RED → GREEN fix | none exists to patch | «no spec to patch — brownfield; survey recommended» |
| Unreproduced | none — no guess-fix | none | «none — not reproduced; no fix applied» (record only, with the instrumentation follow-up) |

## The `added-by-fix` marker

A gap-branch AC is appended to spec §5 as a normal AC plus an adjacent comment:

```md
- AC-09: a discount is applied to an order at most once, regardless of repeated
  apply requests. <!-- added-by-fix: 2026-06-12 -->
```

The marker is **archaeology, not a status** — `clarify`, `sequences`, `plan-tests` and `review`
treat the AC exactly like any other (it must be covered by flows and tests on the next pass).
It only records that the AC entered the spec through a bug, not through `specify` — useful when
auditing why the original spec missed it.

One nuance: «like any other» is a floor, not a discount. An added-by-fix AC is **higher-risk by
construction** — it's evidence the spec already missed this case once — so the next `review` /
`implement` pass verifies it at least as strictly as the rest, with the pinning test that caught
the bug as the minimum baseline, never the whole proof.

## Baseline specs

A `kind: baseline` spec (from `specify --baseline`) is found by the same grep and triaged by the
same table — its §5 ACs record what the code did when it was surveyed, confirmed by the owner. Two
specifics:

- an AC marked `<!-- known-defect: … -->` is **(b) spec-bug** by definition: the fix makes the
  code meet the owner's stated expectation, rewrites the AC to that expectation, and removes the
  marker (and its §8 row) in the same spec patch;
- the RED test for a baseline AC that §9 lists as `unpinned` also fills that row's «Pinned by».

## Unattended (`--policy auto`)

`auto` takes its report from a machine, never from a person, in one of three forms. In each, the
rule is the same: **fix regressions only**. Anything that would change an AC, edit a test, or guess
at a cause returns `ESCALATE: <reason>` with no code change and no commit for that item.
`<slug>` is required under `auto`: an unattended run never guesses the owning feature.

| Report | What is fixed | The pin |
|---|---|---|
| One review finding (passed by `review`'s own loop) | that finding | a new RED test, as in step 3 |
| **No report** — `fix <slug> --policy auto` | every **open** `→ fix` row of the latest `_review/review-*.md`, in record order, one full run each | a new RED test per finding |
| `--verification <file\|->` | every distinct failing check in the output | the failing check itself, once reproduced |

### Open `→ fix` rows

A row whose resolution is `Fix now → fix` or `Fix now (auto) → fix` and that no `_fixes/*.md`
record names in `from_review:`. Each row is one complete fix run: steps 2–6, its own record, its
own commits. One row escalating does not stop the others; an escalated row gets no record and stays
open, so the next delta review sees it again (and escalates it as `no progress` if it returns). No
open rows → nothing to do: `SDD-RESULT: done — no open fix rows`.

### Verification output as the report

1. **Split** the output into distinct failing checks: one per failing test, one per lint/vet
   rule-and-file, one per build error. Duplicates of the same root line are one check.
2. **Reproduce** each with the repo's own command, in the repo (`--root` when given). It must fail
   **the same way** here. That failing run is the GOOD red; quote its line. Passes here →
   `ESCALATE: unreproduced — <check> passes locally`. Fails for an environment reason (a missing
   tool, no network, no Docker) → `ESCALATE: environment — <one line>`.
3. **Triage.** A failing check that already existed before the feature's commits is a regression
   against the repo's own gate. A failing test the feature added is a regression against the AC that
   test asserts (row 2 of the decision table, starting from that AC). Either way, step 2's table
   still applies: if the only way to pass is to change what the test or check asserts, or the AC it
   encodes, that is a spec-bug or a wrong test → `ESCALATE: spec change — <check>`.
4. **GREEN + GATE** as in step 4. **The failing check is never edited, skipped, or silenced**: no
   changed assertion, no skip marker, no lint-ignore comment, no loosened config. The fix is in
   the code under test.
5. **Record** with `from_verification:` set to the check (and `from_review: none`), then commit
   as in step 6.

### Order and result

Items run one at a time, in order, each from a clean tree. A red gate after an item's fix → roll that
item back, `ESCALATE: fix failed — <tier>`, and continue with the next. The final message is the
utility handoff followed by:

| Outcome | `SDD-RESULT` |
|---|---|
| every item fixed and committed | `done — fixed <n>/<n>` |
| nothing to do | `done — no open fix rows` |
| ≥1 item escalated on triage (spec change, gap, no-spec) or unreproduced | `needs_human — <n> escalated: <first item>: <reason> (<m> fixed)` |
| ≥1 item failed its own gate and nothing needed a person | `failed — <item>: fix failed — <tier> (<m> fixed)` |

## No-spec mode (brownfield soft gate)

Two ways in: `docs/features/` doesn't exist at all, or it exists but no spec plausibly owns the
symptom (the bug lives in pre-SDD code). Either way:

- run intake → RED → GREEN → gate → record as usual;
- the record's triage field is `no-spec`, and its «Spec patch» section states why;
- the handoff recommends `/foresdd:survey` (map the codebase so future fixes have something to trace
  to) and, when the same area keeps producing bugs, `/foresdd:specify <area> --baseline` — both
  recommendations, never blockers.

Hard-refusing here would lock out exactly the user this skill serves first: someone with a bug
in a repo that never ran the backbone.
