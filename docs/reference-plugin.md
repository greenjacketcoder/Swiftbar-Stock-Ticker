# Plugin Reference

`plugin.sh` is a single-file SwiftBar plugin that shows one stock quote in the macOS
menu bar. It fetches Finnhub's `/quote` endpoint with `curl`, parses the JSON with
`grep`/`sed`/`awk` (no `jq`), and prints SwiftBar-formatted lines. It always exits `0`.

## Environment variables

| Variable | Default | Effect |
|---|---|---|
| `SYMBOL` | `AAPL` | Ticker symbol requested from Finnhub. Uppercase exchange symbols (`MSFT`, `SPY`, `BRK.B`). |
| `FINNHUB_TOKEN` | `REPLACE_WITH_YOUR_FINNHUB_TOKEN` | Finnhub API key. If unset or left as the placeholder, the plugin renders `N/A` and a hint instead of calling the API. |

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
  for debugging. The dropdown shows this path.

## Menu bar output

Line 1 (the menu bar text): `SYMBOL: $<price> <UP|DOWN> | color=<green|red|gray>`

| Condition | Color | Indicator |
|---|---|---|
| `c > pc` | `green` | `UP` |
| `c < pc` | `red` | `DOWN` |
| `c == pc` | `gray` | (none) |

Dropdown lines (after `---`): previous close, delta and percent (colored the same as
line 1), the saved-response path, and the data source.

## Error states

All errors are fail-soft: the menu bar shows `SYMBOL: N/A` in gray and the dropdown
explains why. The plugin never exits non-zero (SwiftBar would otherwise show its own
error icon).

| State | Dropdown message |
|---|---|
| Token unset/placeholder | `Missing FINNHUB token. Set FINNHUB_TOKEN in your environment.` |
| Empty response body | `Empty response body. See /tmp/finnhub_quote_<SYMBOL>.json` |
| Response contains `"error"` | First 200 chars of the response (e.g. Finnhub's `Invalid API key`) |
| `c`/`pc` not parseable as numbers | `Could not parse c/pc. Raw: <first 160 chars>...` |

## Refresh interval

SwiftBar derives the refresh cadence from the installed **filename**:
`<name>.<interval>.sh` — e.g. `stock.30s.sh` refreshes every 30 seconds,
`stock.5m.sh` every 5 minutes. The `<xbar.refreshTime>30s</xbar.refreshTime>`
metadata tag in the script is honored by xbar, not SwiftBar; with SwiftBar the
filename wins.

## Dependencies

macOS built-ins only: `bash`, `curl`, `grep`, `sed`, `awk`. Nothing to install
beyond [SwiftBar](https://github.com/swiftbar/SwiftBar) itself.

## Related

- [Tutorial: your first ticker](tutorial-getting-started.md)
- [How to configure](howto-configure.md)
- [Why it's built this way](explanation-design.md)
