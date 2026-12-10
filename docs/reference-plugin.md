# Plugin Reference

`plugin.sh` is a single-file SwiftBar plugin that shows one or more stock quotes in the macOS
menu bar. It fetches Finnhub's `/quote` endpoint with `curl` (all symbols at the same
time, 8-second timeout each), parses the JSON with Bash regexes and one `awk` call
per symbol (no `jq`), and prints SwiftBar-formatted lines. It always exits `0`.

## Environment variables

| Variable | Default | Effect |
|---|---|---|
| `SYMBOLS` | `AAPL` | One ticker symbol or a comma-separated list (`AAPL,MSFT,SPY`). Whitespace is stripped and symbols are uppercased. One menu-bar line per symbol; SwiftBar cycles through them. |
| `FINNHUB_TOKEN` | `REPLACE_WITH_YOUR_FINNHUB_TOKEN` | Finnhub API key. If unset or left as the placeholder, the plugin renders `N/A` and a hint (with a setup-guide link) instead of calling the API. |

SwiftBar runs plugins under launchd, so shell exports are not visible to the plugin.
See [How to configure](howto-configure.md#set-your-finnhub-token) for the two ways
that actually work.

## Data source

- Endpoint: `https://finnhub.io/api/v1/quote?symbol=<SYMBOL>&token=<FINNHUB_TOKEN>`
- Fields consumed from the response:

| Field | Meaning | If missing |
|---|---|---|
| `c` | Current price | Plugin shows `N/A` (required) |
| `pc` | Previous close | Plugin shows `N/A` (required) |
| `d` | Change vs previous close | Computed as `c - pc` via `awk` |
| `dp` | Change percent | Computed as `(c - pc) / pc * 100` (`0` when `pc` is `0`) |

- The raw response is saved to `/tmp/finnhub_quote_<SYMBOL>.json` on every refresh,
  for debugging. The dropdown shows this path. The previous file is deleted before
  each fetch, so a failed fetch never shows the last price as current.

## Menu bar output

One line per configured symbol before the `---` separator (SwiftBar cycles the
menu bar through them): `SYMBOL: $<price> <UP|DOWN> | color=<green|red|gray>`

| Condition | Color | Indicator |
|---|---|---|
| `c > pc` | `green` | `UP` |
| `c < pc` | `red` | `DOWN` |
| `c == pc` | `gray` | (none) |

Dropdown lines (after `---`): one summary line per symbol (price, indicator,
previous close, delta and percent, colored like its menu-bar line), the
saved-responses path pattern, the data source, and a Setup guide link.

## Error states

All errors are fail-soft and **per-symbol**: a failing symbol shows `N/A` in
gray while other symbols keep updating, and the dropdown explains why. The
plugin never exits non-zero (SwiftBar would otherwise show its own error icon).

| State | Dropdown message |
|---|---|
| Token unset/placeholder | `Missing Finnhub token. Edit the token= line in this file.` + env-var caveat + setup-guide link |
| No response (network down, or no answer in 8 seconds) | `<SYMBOL>: empty response (network down or timed out)` |
| Response contains `"error"` | `<SYMBOL>:` + first 200 chars of the response (e.g. Finnhub's `Invalid API key`) |
| `c`/`pc` not parseable as numbers | `<SYMBOL>: could not parse c/pc. Raw: <first 120 chars>...` |
| All-zero quote (`c=0` and `pc=0`) | `<SYMBOL>: no quote data (unknown or delisted symbol?)` — Finnhub returns zeros for unknown symbols; shown as N/A, never as `$0.00` |
| Empty symbol list | `No symbols configured. Edit the symbols= line in this file.` |

## Refresh interval

SwiftBar derives the refresh cadence from the installed **filename**:
`<name>.<interval>.sh` — e.g. `stock.30s.sh` refreshes every 30 seconds,
`stock.5m.sh` every 5 minutes. The `<xbar.refreshTime>30s</xbar.refreshTime>`
metadata tag in the script is honored by xbar, not SwiftBar; with SwiftBar the
filename wins.

## Dependencies

macOS built-ins only: `bash`, `curl`, `tr`, `awk`. Nothing to install
beyond [SwiftBar](https://github.com/swiftbar/SwiftBar) itself.

## Related

- [Tutorial: your first ticker](tutorial-getting-started.md)
- [How to configure](howto-configure.md)
- [Why it's built this way](explanation-design.md)
