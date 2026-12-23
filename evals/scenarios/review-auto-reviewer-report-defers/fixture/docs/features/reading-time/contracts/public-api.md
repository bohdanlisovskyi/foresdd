# Public API — reading-time

Derived from spec §5 AC-01…AC-03. Module `readtime.core`.

| Name | Signature | Returns |
|---|---|---|
| `WORDS_PER_MINUTE` | constant | `200` (ADR-0001) |
| `word_count` | `word_count(text: str) -> int` | number of whitespace-separated words |
| `minutes` | `minutes(text: str) -> int` | words ÷ 200, rounded up; 0 for empty text |
| `label` | `label(text: str) -> str` | `"under a minute"` for 0 minutes, else `"<N> min read"` |
