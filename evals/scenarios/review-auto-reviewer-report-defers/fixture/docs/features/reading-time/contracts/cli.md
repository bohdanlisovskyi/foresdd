# CLI contract — reading-time

Derived from spec §5 AC-03, AC-04.

| Invocation | Output (stdout) | stderr | Exit status |
|---|---|---|---|
| `python3 -m readtime <file>` (readable draft) | the label, e.g. `3 min read` or `under a minute`, one line | — | 0 |
| `python3 -m readtime <file>` (unreadable draft) | nothing | `error: cannot read <file>: <reason>` | 1 |
| `python3 -m readtime` with no or extra arguments | nothing | `usage: python3 -m readtime <file>` | 2 |
