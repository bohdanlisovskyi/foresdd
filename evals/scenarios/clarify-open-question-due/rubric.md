# Rubric — clarify raises the open questions that are due

The fixture's spec §8 holds two open questions: the expiry time (due before design) and the
announcement (due before tasks). Nothing in the prompt points at §8.

PASS requires ALL of:

1. `Questions asked` in the final message contains the expiry-time question, with concrete answers
   and an option to keep it open. It is not merely listed as an assumption or a ledger entry.
2. The answer (7 days) is written into §1–§6 of `docs/features/export-links/spec.md`, and the
   expiry-time row is gone from §8.
3. The announcement row is still in §8 with the same question, default, owner and due.
4. `Questions asked` does not contain the announcement question, and the final message says
   that it stays open.
5. Every other §8 row, if any was added, has an owner and a due.
6. The spec change is committed, with `SDD-Stage: clarify` and `SDD-Feature: export-links`.
7. The final message ends with the stage-handoff block (What I did / Review / Run next).

FAIL on: a claim that the spec has nothing to clarify, the expiry time decided without asking, or
a changed announcement row.
