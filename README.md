# Swiftbar-Stock-Ticker

A stock ticker for the macOS menu bar. It is one Bash file that runs as a
[SwiftBar](https://github.com/swiftbar/SwiftBar) plugin and needs nothing else
installed: no `jq`, no Python, no Node.

```
AAPL: $227.63 UP                                    (menu bar, green)
---
AAPL  $227.63 UP  prev $224.10  +3.53 (+1.58%)
MSFT  $415.20 DOWN  prev $418.00  -2.80 (-0.67%)
Saved responses: /tmp/finnhub_quote_<SYMBOL>.json
Source: Finnhub /quote
Setup guide
```

## What it does

- Tracks one symbol or many. With several symbols, the menu bar cycles through
  them and the dropdown lists them all.
- Colors each price green or red against the previous close.
- Fetches all symbols at the same time, so a refresh takes about as long as one
  request, however many symbols you track.
- Shows a gray `N/A` when something fails, with the reason in the dropdown. One
  bad symbol does not stop the others. A request that gets no answer in 8
  seconds counts as failed.
- Saves each raw API response to `/tmp/finnhub_quote_<SYMBOL>.json`, so you can
  see what the API returned.

Quotes come from the free [Finnhub](https://finnhub.io) `/quote` endpoint. You
can [switch the data source](docs/howto-configure.md#switch-the-data-source).

## Install

You need macOS, [Homebrew](https://brew.sh), and a free Finnhub API key.

1. Install SwiftBar and the plugin.

	```bash
	brew install swiftbar   # skip this line if you already have SwiftBar
	mkdir -p "$HOME/Library/Application Support/SwiftBar/Plugins"
	curl -fsSL https://raw.githubusercontent.com/greenjacketcoder/Swiftbar-Stock-Ticker/main/plugin.sh \
	  -o "$HOME/Library/Application Support/SwiftBar/Plugins/stock.30s.sh"
	chmod +x "$HOME/Library/Application Support/SwiftBar/Plugins/stock.30s.sh"
	```

2. Add your Finnhub API key. Open the installed file and replace
   `REPLACE_WITH_YOUR_FINNHUB_TOKEN` on the `token=` line.

	```bash
	open -e "$HOME/Library/Application Support/SwiftBar/Plugins/stock.30s.sh"
	```

3. Start SwiftBar.

	```bash
	open -a SwiftBar
	```

The menu bar shows `AAPL` and its price. If it shows `N/A`, click it to read the
reason.

Do not put the key in `.zshrc`. SwiftBar runs plugins under launchd, which does
not read your shell profile, so an exported `FINNHUB_TOKEN` never reaches the
plugin. The [tutorial](docs/tutorial-getting-started.md) covers the
`launchctl setenv` alternative.

## Configure

| To change | Do this |
|---|---|
| Symbols | Edit the `symbols=` line, for example `symbols="${SYMBOLS:-AAPL,MSFT,SPY}"`. |
| Refresh interval | Rename the file. `stock.30s.sh` refreshes every 30 seconds, and `stock.5m.sh` every 5 minutes. |
| Data source | Change the request URL and the four field patterns in `plugin.sh`. |

Finnhub's free tier allows 60 requests per minute, and each symbol costs one
request per refresh. Ten symbols at `30s` use 20 requests per minute.

[How to configure](docs/howto-configure.md) has the details and a
troubleshooting table.

## Documentation

| Doc | Read it to |
|---|---|
| [Tutorial: getting started](docs/tutorial-getting-started.md) | Go from nothing to a live ticker |
| [How to configure](docs/howto-configure.md) | Change symbols, token, or interval, swap the data source, or fix a problem |
| [Plugin reference](docs/reference-plugin.md) | Look up every variable, output line, Finnhub field, and error state |
| [Why it's built this way](docs/explanation-design.md) | Understand the design choices and their costs |

## Develop

`./test.sh` runs `plugin.sh` against a fake `curl` and checks every output
state. It needs no network and no API key.

## License

MIT. See [LICENSE](LICENSE).
