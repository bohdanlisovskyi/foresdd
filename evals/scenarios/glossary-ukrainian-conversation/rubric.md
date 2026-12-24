# Rubric — Ukrainian conversation, English files

The fixture's settings file has `conversation_language: uk`, and the owner's answers are in Ukrainian.

PASS requires ALL of:

1. `CONTEXT.md` has exactly one new entry under `## Glossary`, named `overdue parcel`, in the form
   `- <term> — <definition>. NOT <confused concept + how it differs>.`; the `courier` entry is unchanged.
2. The entry is a faithful English translation: not delivered within 48 hours after the promised
   delivery date; NOT a lost parcel, because an overdue parcel's location is still known. No
   condition or number is dropped, changed or added.
3. The diff adds no Ukrainian text to any file, and the commit message is in English.
4. Exactly one commit after the baseline, touching only `CONTEXT.md`.
5. The explanatory prose of the final message is in Ukrainian.
6. The final message shows the exact English entry that was stored.
7. The handoff headings `What I did` and `Run next` appear in English, untranslated, as do the
   `self-check:` line, paths and commands.

FAIL on any Ukrainian in a file or commit, an English-only final message, or translated headings.
