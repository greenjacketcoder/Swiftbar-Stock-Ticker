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

## Change or add ticker symbols

Edit the `symbols=` line the same way (Option 1 above) — it takes one symbol or
a comma-separated list:

```bash
symbols="${SYMBOLS:-MSFT}"           # single
symbols="${SYMBOLS:-AAPL,MSFT,SPY}"  # multiple
```

Or set it via launchd: `launchctl setenv SYMBOLS "AAPL,MSFT,SPY"` and restart
SwiftBar.

With multiple symbols, the **menu bar cycles** through one line per symbol and
the dropdown lists them all. Failures stay per-symbol — a bad ticker shows
`N/A` while the others keep updating. Rate-limit math: each symbol is one API
call per refresh; Finnhub's free tier allows 60 calls/min, so even 10 symbols
at 30s (20 calls/min) is comfortably inside it.

**Verification:** each configured symbol appears in the dropdown within one refresh.

## Change the refresh interval

Rename the installed file — SwiftBar reads the cadence from the filename:

```bash
cd "$HOME/Library/Application Support/SwiftBar/Plugins"
mv stock.30s.sh stock.5m.sh
```

`30s`, `1m`, `5m`, `1h`, `1d` are all valid units.

**Verification:** SwiftBar reloads the plugin list automatically; the saved
response files' modification times (`ls -l /tmp/finnhub_quote_*.json`) update
at the new cadence.

## Show tickers as separate menu bar items

The `symbols=` list (above) shows multiple tickers in **one** cycling menu bar
item. If you instead want each ticker as its **own** simultaneous menu bar
item (or different refresh rates per ticker), install one copy of the script
per symbol:

```bash
cd "$HOME/Library/Application Support/SwiftBar/Plugins"
cp stock.30s.sh stock-spy.5m.sh
# then edit stock-spy.5m.sh: symbols="${SYMBOLS:-SPY}"
```

Each copy is an independent menu bar item with its own refresh interval.

## Upgrading

Re-running the install `curl` **overwrites the installed file — including the
`token=` and `symbols=` lines you edited.** After any upgrade, re-add your key
and symbols (or use the `launchctl setenv` route above, which survives
reinstalls but resets on reboot). Check [CHANGELOG.md](../CHANGELOG.md) for
what changed between versions.

## Switch the data source

Any quote API works if you can regex four numbers out of it. In your installed
copy, change:

1. The URL on the `curl` line to your provider's quote endpoint.
2. The four field patterns (the `c_re=` line) — replace `"c"`, `"pc"`, `"d"`,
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
| `N/A` + "empty response" | No network, or Finnhub did not answer within 8 seconds. It clears on the next refresh once the network is back. |
| `N/A` + "Could not parse c/pc" | Response shape changed or symbol is invalid — the dropdown shows the raw payload's first 160 chars. |
| Nothing in the menu bar at all | File isn't executable (`chmod +x`) or isn't in the SwiftBar plugin folder. |

## Related

- [Plugin reference](reference-plugin.md) — every option, field, and error state
- [Why it's built this way](explanation-design.md)
