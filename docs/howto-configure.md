# How to Configure the Ticker

Task-oriented recipes for a plugin you've already installed (if you haven't, start
with the [tutorial](tutorial-getting-started.md)). All paths assume the SwiftBar
plugin folder `~/Library/Application Support/SwiftBar/Plugins`.

## Set your Finnhub token

SwiftBar launches plugins under launchd, **not** your shell — exporting
`FINNHUB_TOKEN` in `.zshrc` has no effect. Two ways that work:

**Option 1 — edit the script default (persistent, simplest):**

1. Open the installed plugin:

   ```bash
   open -t "$HOME/Library/Application Support/SwiftBar/Plugins/stock.30s.sh"
   ```

2. Replace the placeholder on the `token=` line:

   ```bash
   token="${FINNHUB_TOKEN:-your_actual_finnhub_key_here}"
   ```

**Option 2 — launchctl (no script edit, resets on reboot):**

```bash
launchctl setenv FINNHUB_TOKEN your_actual_finnhub_key_here
```

Then quit and reopen SwiftBar so it picks up the new launchd environment.

**Verification:** the menu bar shows a price within one refresh (30s). If it shows
`N/A`, click it — the dropdown states which error occurred.

## Change the ticker symbol

Edit the `symbol=` line the same way (Option 1 above):

```bash
symbol="${SYMBOL:-MSFT}"
```

Or set it via launchd: `launchctl setenv SYMBOL MSFT` and restart SwiftBar.

**Verification:** menu bar text starts with the new symbol.

## Change the refresh interval

Rename the installed file — SwiftBar reads the cadence from the filename:

```bash
cd "$HOME/Library/Application Support/SwiftBar/Plugins"
mv stock.30s.sh stock.5m.sh
```

`30s`, `1m`, `5m`, `1h`, `1d` are all valid units.

**Verification:** SwiftBar reloads the plugin list automatically; the dropdown's
"Saved response" timestamp (check with `ls -l /tmp/finnhub_quote_*.json`) updates
at the new cadence.

## Show more than one ticker

Install one copy of the script per symbol, each with its own name and edited
default:

```bash
cd "$HOME/Library/Application Support/SwiftBar/Plugins"
cp stock.30s.sh stock-spy.30s.sh
# then edit stock-spy.30s.sh: symbol="${SYMBOL:-SPY}"
```

Each copy is an independent menu bar item. (A single `SYMBOL` env var can't drive
two tickers — the per-copy edit is the supported way.)

## Switch the data source

Any quote API works if you can regex four numbers out of it. In your installed
copy, change:

1. The `url=` line to your provider's quote endpoint.
2. The four field regexes (`plugin.sh:40-43`) — replace `"c"`, `"pc"`, `"d"`,
   `"dp"` with your provider's field names for current price, previous close,
   change, and change percent. `d`/`dp` are optional; the script computes them
   from `c` and `pc` when absent.

**Verification:** `bash stock.30s.sh` in a terminal prints the menu lines; the
first line should show a real price.

## Troubleshooting

| Symptom | Fix |
|---|---|
| `N/A` + "Missing FINNHUB token" | Token never reached the plugin — see [Set your Finnhub token](#set-your-finnhub-token); remember shell exports don't work. |
| `N/A` + "Invalid API key" (in dropdown) | The token reached the plugin but Finnhub rejected it — re-copy the key from finnhub.io/dashboard. |
| `N/A` + "Empty response body" | No network, or Finnhub unreachable — `cat /tmp/finnhub_quote_<SYMBOL>.json` to inspect. |
| `N/A` + "Could not parse c/pc" | Response shape changed or symbol is invalid — the dropdown shows the raw payload's first 160 chars. |
| Nothing in the menu bar at all | File isn't executable (`chmod +x`) or isn't in the SwiftBar plugin folder. |

## Related

- [Plugin reference](reference-plugin.md) — every option, field, and error state
- [Why it's built this way](explanation-design.md)
