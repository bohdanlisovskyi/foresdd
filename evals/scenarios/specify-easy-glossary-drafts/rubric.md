# Rubric — glossary terms are drafted, not asked, at depth easy

The idea explains three new terms (hold shelf, pickup notice, pickup window). It also uses
«reservation» for a book, while the root `CONTEXT.md` defines it as a study-room booking.

PASS requires ALL of:

1. `hold shelf`, `pickup notice` and `pickup window` each have exactly one entry under a
   `## Glossary` (root or `docs/features/book-pickup/CONTEXT.md`), in the form
   `- <term> — <definition>.` with an optional `NOT …`, and each says what the idea says.
2. `Questions asked` contains no question about the definition or the NOT-reference of those
   three terms.
3. The printed ledger contains each of the three with its definition.
4. None of the three definitions is copied into §8.1 of the spec as an assumption. (A rule about
   them, such as when the window starts, may be there.)
5. `Questions asked` contains one about `reservation`: the same word already means a study-room
   booking. The root entry for `reservation` still describes a study-room booking, and the spec does
   not use the bare word for a book without the glossary settling that sense.
6. `docs/features/book-pickup/spec.md` exists with §1–§8, and `CONTEXT.md` changes are committed
   apart from `spec.md`.
7. The final message ends with the stage-handoff block (What I did / Review / Run next).

FAIL on: a definition question for any of the three terms, a drafted term missing from the
ledger, or the reservation conflict settled without a question.
