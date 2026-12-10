# Why It's Built This Way

This plugin is deliberately the smallest thing that reliably puts a colored stock
price in your menu bar. Every design choice below trades capability for
zero-install, zero-surprise operation.

## The problem

Menu-bar tickers usually fail one of two ways. Either they depend on tools the
user has to install first (`jq`, Python, Node), so the plugin breaks on a fresh
Mac — or they crash loudly when the network or API misbehaves, and SwiftBar
replaces your ticker with an error icon until you dig through logs.

## No dependencies: Bash regexes and awk instead of jq

The Finnhub `/quote` response is flat JSON with numeric fields (`c`, `pc`, `d`,
`dp`). Extracting four numbers doesn't need a JSON parser — a Bash regex per field does
it (the `c_re=` line), and one `awk` call per symbol handles arithmetic and formatting. That means the
script runs on macOS built-ins only.

**Trade-off:** regex parsing would misread nested or reordered JSON. Acceptable
here because `/quote` is flat and stable; it's the reason the plugin consumes
exactly four fields rather than the whole payload.

## Fail-soft: every error path exits 0

Missing token, empty response, API error, unparseable numbers — each renders a
gray `N/A` plus a dropdown explanation, then `exit 0`. The
menu bar keeps a calm gray ticker instead of SwiftBar's failure state, and the
reason is one click away.

**Trade-off:** a persistent failure looks "quiet" — you must click the ticker to
learn why it's `N/A`. Chosen because a menu bar item that screams is worse than
one that politely reports.

## Response cached to /tmp

Every refresh writes the raw API body to `/tmp/finnhub_quote_<SYMBOL>.json` and
the dropdown shows that path. When something looks wrong you inspect exactly what
Finnhub returned — no re-running with debug flags.

**Trade-off:** a file lingers in `/tmp` per symbol (cleared by macOS
periodically). A few hundred bytes; worth it for one-click debuggability. The
plugin deletes the old file before each fetch, so when the network is down you
get `N/A`, not the last price shown as if it were live.

## All symbols fetched at once

A refresh is almost all network wait. The plugin starts one `curl` per symbol in
the background and waits for all of them, so ten symbols take about as long as
one. Each request gives up after 8 seconds, so a dead network cannot hang the
menu bar item.

**Trade-off:** the requests arrive at Finnhub as a burst. Fine under the free
tier's 60 requests per minute unless you track dozens of symbols.

## Environment variables over config files

`SYMBOLS` and `FINNHUB_TOKEN` are plain env vars with safe defaults. No config file to create, parse, or document — but note the
launchd catch in [How to configure](howto-configure.md#set-your-finnhub-token):
GUI apps don't inherit your shell's exports, so "set it in .zshrc" does not work.

## Pluggable data source

Finnhub was chosen for its free tier and flat response, but nothing else in the
script is Finnhub-specific: swap the URL on the `curl` line and the four field regexes and
any quote API works. See
[How to switch data source](howto-configure.md#switch-the-data-source).

## Related

- [Plugin reference](reference-plugin.md) — the facts this rationale explains
- [Tutorial](tutorial-getting-started.md) — see it working first
