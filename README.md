# Swift-Bar-Stock-Ticker

macOS menu-bar market ticker for [SwiftBar](https://github.com/swiftbar/SwiftBar).
Single-file Bash with no extra installs — no `jq`, no Python. Tracks **one or
many symbols** (`SYMBOLS="AAPL,MSFT,SPY"` — the menu bar cycles through them),
colors each price green/red vs previous close, fails politely (gray `N/A` + a
reason in the dropdown), and caches each API response to `/tmp` for one-glance
debugging. Data source is Finnhub's free `/quote` endpoint, and it's pluggable.

```
AAPL: $227.63 UP        <- menu bar, green
--------------------
Prev close: $224.10
Delta: +3.53  Percent: +1.58%
Saved response: /tmp/finnhub_quote_AAPL.json
Source: Finnhub /quote
```

## Quick install

```bash
brew install swiftbar   # skip if SwiftBar is already installed
mkdir -p "$HOME/Library/Application Support/SwiftBar/Plugins"
curl -fsSL https://raw.githubusercontent.com/greenjacketcoder/Swift-Bar-Stock-Ticker/main/plugin.sh \
  -o "$HOME/Library/Application Support/SwiftBar/Plugins/stock.30s.sh"
chmod +x "$HOME/Library/Application Support/SwiftBar/Plugins/stock.30s.sh"
open -a SwiftBar
```

Then add your free [Finnhub](https://finnhub.io) API key — **note:** SwiftBar runs
plugins under launchd, so exporting `FINNHUB_TOKEN` in your shell profile does
nothing. Edit the installed file's `token=` line instead (or use `launchctl
setenv`); both are covered step-by-step in the
[tutorial](docs/tutorial-getting-started.md).

The `30s` in the filename is the refresh interval — rename to `stock.5m.sh` for
every 5 minutes. To track more than one stock, edit the `symbols=` line
(e.g. `symbols="${SYMBOLS:-AAPL,MSFT,SPY}"`) — details in
[How to configure](docs/howto-configure.md).

## Documentation

| Doc | For |
|---|---|
| [Tutorial: getting started](docs/tutorial-getting-started.md) | Zero to a live ticker in 3 steps |
| [How to configure](docs/howto-configure.md) | Change symbol/token/interval, multiple tickers, swap data source, troubleshooting |
| [Plugin reference](docs/reference-plugin.md) | Every env var, output line, Finnhub field, and error state |
| [Why it's built this way](docs/explanation-design.md) | Design rationale and trade-offs |

## License

MIT — see [LICENSE](LICENSE).
