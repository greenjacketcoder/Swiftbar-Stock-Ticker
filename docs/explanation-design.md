# Why It's Built This Way

This plugin is deliberately the smallest thing that reliably puts a colored stock
price in your menu bar. Every design choice below trades capability for
zero-install, zero-surprise operation.

## The problem

Menu-bar tickers usually fail one of two ways. Either they depend on tools the
user has to install first (`jq`, Python, Node), so the plugin breaks on a fresh
Mac — or they crash loudly when the network or API misbehaves, and SwiftBar
replaces your ticker with an error icon until you dig through logs.

## No dependencies: grep/sed/awk instead of jq

The Finnhub `/quote` response is flat JSON with numeric fields (`c`, `pc`, `d`,
`dp`). Extracting four numbers doesn't need a JSON parser — a regex per field does
it (`plugin.sh:40-43`), and `awk` handles arithmetic and formatting. That means the
script runs on macOS built-ins only.

**Trade-off:** regex parsing would misread nested or reordered JSON. Acceptable
here because `/quote` is flat and stable; it's the reason the plugin consumes
exactly four fields rather than the whole payload.

## Fail-soft: every error path exits 0

Missing token, empty response, API error, unparseable numbers — each renders a
gray `N/A` plus a dropdown explanation, then `exit 0` (`plugin.sh:13-51`). The
menu bar keeps a calm gray ticker instead of SwiftBar's failure state, and the
reason is one click away.

**Trade-off:** a persistent failure looks "quiet" — you must click the ticker to
learn why it's `N/A`. Chosen because a menu bar item that screams is worse than
one that politely reports.

## Response cached to /tmp

Every refresh writes the raw API body to `/tmp/finnhub_quote_<SYMBOL>.json` and
the dropdown shows that path. When something looks wrong you inspect exactly what
Finnhub returned — no re-running with debug flags.

**Trade-off:** a stale file lingers in `/tmp` per symbol (cleared by macOS
periodically). A few hundred bytes; worth it for one-click debuggability.

## Environment variables over config files

`SYMBOL` and `FINNHUB_TOKEN` are plain env vars with safe defaults
(`plugin.sh:10-11`). No config file to create, parse, or document — but note the
launchd catch in [How to configure](howto-configure.md#set-your-finnhub-token):
GUI apps don't inherit your shell's exports, so "set it in .zshrc" does not work.

## Pluggable data source

Finnhub was chosen for its free tier and flat response, but nothing else in the
script is Finnhub-specific: swap the `url=` line and the four field regexes and
any quote API works. See
[How to switch data source](howto-configure.md#switch-the-data-source).

## Related

- [Plugin reference](reference-plugin.md) — the facts this rationale explains
- [Tutorial](tutorial-getting-started.md) — see it working first
