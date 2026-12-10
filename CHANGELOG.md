# Changelog

## v1.4 — 2026-12-10

- **Faster refresh.** All symbols are fetched at the same time, so a refresh
  takes about as long as one request instead of one request per symbol.
  Parsing now uses Bash regexes and one `awk` call per symbol (was about 20
  short-lived processes per symbol).
- **8-second timeout per request.** A dead network can no longer hang the
  menu bar item.
- **No stale prices.** The saved response is deleted before each fetch.
  Before, a failed fetch re-read the previous response and showed the old
  price as current.
- Added `test.sh`, a self-check that runs the plugin against a fake `curl`.
- Repository renamed to `Swiftbar-Stock-Ticker`. Old links redirect.

## v1.3 — 2026-07-10

- **Multi-symbol support.** Set `SYMBOLS="AAPL,MSFT,SPY"` (or edit the
  `symbols=` line) — one menu-bar line per symbol (SwiftBar cycles through
  them), all symbols listed in the dropdown. Per-symbol failures stay isolated:
  one bad symbol shows N/A while the rest keep updating.
- **Zero-quote guard.** Finnhub returns all-zero quotes for unknown/delisted
  symbols; these now show `N/A` ("no quote data") instead of a plausible-looking
  `$0.00`.
- **Fixed the shebang.** `#!/bin/bash` was below the license header (line 3),
  making it inert; it's now line 1, and the file is marked executable in git.
- **Honest missing-token message.** The dropdown now says to edit the `token=`
  line (shell env vars don't reach SwiftBar) and links the setup guide, instead
  of advising the env-var route that doesn't work.
- **Relicensed under MIT** (was all-rights-reserved, which contradicted the
  documented edit-the-script workflow).
- Filled in the plugin author metadata; docs corrected to not overclaim
  ("one-glance debugging" via the saved response file, no timestamp in the
  dropdown).

## v1.2 and earlier

- Single-symbol Finnhub menu-bar ticker: green/red vs previous close,
  fail-soft error states (missing token, empty response, API error,
  unparseable payload), raw API responses cached to
  `/tmp/finnhub_quote_<SYMBOL>.json` for debugging. No dependencies beyond
  macOS built-ins.
