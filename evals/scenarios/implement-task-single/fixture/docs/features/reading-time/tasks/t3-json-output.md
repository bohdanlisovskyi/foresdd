---
id: T3
layer: app
deps: [T2]
blocks: []
acs: [AC-05]
files_hint: [readtime/__main__.py, tests/test_cli.py]
context_budget: "S"
status: todo
step: ""
---

# T3 — Add --json output to the editor CLI

## Why (user story)

US-3 — the publishing pipeline reads a draft's reading time as structured data. *(spec §4)*

## Inlined context

`--json` prints one object with `minutes` and `label`; same file handling as T2. *(spec §5, AC-05)*

## Acceptance criteria

- AC-05 as in spec §5. *(spec §5)*

## Data delta

none

## API contract

none — CLI `python3 -m readtime --json <file>`.

## Definition of Done

python3 -m readtime --json <file> prints one JSON object with minutes and label.
