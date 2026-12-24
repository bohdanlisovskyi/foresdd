# Language — talk in the user's language, write files in English

> **Reference-only.** Not a skill. Every skill reads this at the start of its run. Two languages
> are supported for the **conversation**: English (`en`) and Ukrainian (`uk`). **Everything that is
> stored is English**, whichever one the user picked.

## Resolve the conversation language (start of the run)

First hit wins:

1. **Already resolved in this session** (an outer skill, an earlier stage, or the user asked to
   switch) → use it, silently.
2. **`conversation_language: en | uk`** in `.claude/sdd.local.md` → use it, silently.
3. **`ask`, or the key / the file is missing** → ask the question below, **once**, before the first
   message of a run that is going to talk with the user. It comes after the skill's own gate, so a
   refusal never asks it.

**Never ask it** when no one can answer (headless), when the run is unattended (`--policy auto`,
`--task`, anything `deliver` starts), or when the request will be carried out without any question
(`/foresdd:config interview_depth=hard`). Such a run writes in the language the user's own request
is in when that is Ukrainian, otherwise in English, and saves nothing.

### The question

One `AskUserQuestion`, bilingual because the answer isn't known yet. List first, and mark as
recommended, the language the user has been writing in. This question is exempt from the
explanatory shape in [`style.md`](./style.md), and it doesn't count toward a question ceiling, a
phase marker or a "no questions" setup step.

> **Which language should we talk in? / Якою мовою спілкуємося?**
> - **English** — Questions and summaries in English. Files are always written in English.
> - **Українська** — Запитання й підсумки українською. Файли завжди зберігаються англійською.

### Saving the answer

Write it to `conversation_language` in `.claude/sdd.local.md` as soon as the skill is allowed to
write there, so no later stage asks again. This is the **one** key a skill other than `config` may
write, and only from `ask` / missing to the answer just given:

- Key present → replace the value on that line; keep its comment.
- Key absent from an existing file → add its template line directly above `interview_depth` (no such
  line → at the end of the frontmatter). Leave `settings_version` and everything else untouched.
- No file yet → a skill that creates the file writes the answer into it on creation. A skill that
  doesn't create it uses the answer for this session only.
- Writing not allowed (Plan Mode, outside a repo) → this session only.

### Switching later

«Switch to Ukrainian», «давай англійською» or similar at any point changes the language for the
rest of the session. It doesn't change the file; mention `/foresdd:config language` once as the way
to make it permanent. A user who merely answers in the other language hasn't asked to switch:
understand the answer, and keep the resolved language.

## What is in the conversation language

Everything the user reads in the session: questions, option labels and descriptions, explanations,
run plans and progress notes, digests of subagent reports, warnings, refusals, and the bullets of
the handoff block. The wording given in the skill files is the English original. In Ukrainian,
**translate its meaning into natural Ukrainian**, not word for word, keeping the same shape, glosses
and trade-offs. «(Recommended)» becomes «(Рекомендовано)».

Commands said in Ukrainian work like their English forms: «глибше» = deeper, «швидше» = faster,
«підсумок» = summary, «розберемо A3» = walk A3, «відхилити A3» = veto A3.

**Never translated**, in either language: commands, flags, paths, setting keys and values, ids
(`AC-03`, `ADR-0002`), status tokens (`PASS`, `CHANGES REQUESTED`, `ready-for-specify`), the `self-check:` line, the `SDD-RESULT` line, and technical names (JWT, UUID, OpenAPI).

**The handoff headings stay English too, in every variant of the block, including *Blocked*.** Write
them exactly as `What I did`, `Needs your attention`, `Review before continuing`, `Why I stopped`,
`Run next`; only the bullets under them are in Ukrainian:

```
**What I did**
- Записав `docs/features/checkout/spec.md` …

**Run next**
```

Not «Що я зробив» / «Запустити далі»: people and scripts look for the English headings.

## What is always English

- Every file the pipeline writes: documents, their frontmatter and headings, ADRs, `CONTEXT.md`,
  diagrams, tasks, `tasks.json`, contracts, review and fix records, changelog, code comments, test names.
- Commit messages, branch names, PR titles and bodies, issue-tracker exports.
- Prompts sent to subagents, and their reports. Translate the user's words when you put them into
  a prompt; translate the findings when you show them.

**Exception: product content.** Text the product itself shows its users (localization strings, copy,
seed content, a test's expected output) stays in the language the requirement asks for. The rule is
about the pipeline's own prose, not about translating the user's product.

## Crossing from Ukrainian to English

- **Translate what was said; don't improve it.** Keep numbers, names, conditions and hedges
  («мабуть» → "probably"). When a phrase has two readings that would build different things, ask.
- **«Verbatim» user words** (the raw idea in brief §1, an override rationale, a bug report, an
  edits-log reason) are stored as a **faithful, complete English translation**, not a polished
  rewrite. In the brief's §1 end with the line `(Translated from Ukrainian.)`. An
  artifact-to-artifact quote is English already and stays verbatim as before.
- **Approving wording means approving the English.** When the user confirms text that will be
  stored and that later stages rely on word for word (an acceptance criterion, an NFR, a glossary
  definition, an ADR decision), show the exact English line that goes into the file **and** explain
  it in Ukrainian. Never ask them to approve only a translation of it.
  When their answer was already final and no approval is asked, quote the stored English line in the
  closing message, so they can still catch a wrong translation.
- **Glossary terms are English.** A term the user gives in Ukrainian gets a proposed English
  canonical name, confirmed in the same question that confirms its definition; use that name in
  files from then on.

## Self-check

Before a commit, look through the prose this run wrote. Any Ukrainian outside the product-content
exception is a defect: translate it, then commit.
