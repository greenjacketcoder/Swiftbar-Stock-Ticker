# Tutorial: A Live Stock Ticker in Your Menu Bar

You'll put a live, color-coded stock price in your macOS menu bar: green when the
price is above yesterday's close, red when below, with the details one click away.
About five minutes, nothing to install except SwiftBar.

## What you'll need

- macOS with [SwiftBar](https://github.com/swiftbar/SwiftBar) (`brew install swiftbar`
  or download from the repo). On first launch SwiftBar asks you to choose a plugin
  folder — the default `~/Library/Application Support/SwiftBar/Plugins` is assumed here.
- A free Finnhub API key: sign up at [finnhub.io](https://finnhub.io), copy the key
  from your dashboard.

## Step 1: Install the plugin

```bash
mkdir -p "$HOME/Library/Application Support/SwiftBar/Plugins"
curl -fsSL https://raw.githubusercontent.com/greenjacketcoder/Swift-Bar-Stock-Ticker/main/plugin.sh \
  -o "$HOME/Library/Application Support/SwiftBar/Plugins/stock.30s.sh"
chmod +x "$HOME/Library/Application Support/SwiftBar/Plugins/stock.30s.sh"
open -a SwiftBar
```

The filename `stock.30s.sh` is meaningful: SwiftBar refreshes the plugin every 30
seconds because the name says so.

You'll see **`AAPL: N/A`** in gray in your menu bar. That's correct — the plugin is
running but has no API key yet, and it tells you so instead of erroring.

## Step 2: Add your Finnhub key

Your shell's environment doesn't reach SwiftBar (it runs plugins under launchd), so
put the key into the script's default:

```bash
open -t "$HOME/Library/Application Support/SwiftBar/Plugins/stock.30s.sh"
```

Find this line near the top and replace the placeholder with your key:

```bash
token="${FINNHUB_TOKEN:-your_actual_finnhub_key_here}"
```

Save and close.

## Step 3: Watch it go live

Within 30 seconds the menu bar changes to something like:

```
AAPL: $227.63 UP
```

— in green if Apple is trading above yesterday's close, red with `DOWN` if below.
Click it: the dropdown shows previous close, the day's delta and percent move, and
where the raw API response is saved.

## What you built

A zero-dependency menu bar ticker: one Bash script, refreshed every 30 seconds,
that fails politely (gray `N/A` + a reason) instead of breaking. From here:

- Track a different symbol, speed up refresh, or add a second ticker —
  [How to configure](howto-configure.md)
- Every field, color rule, and error state — [Plugin reference](reference-plugin.md)
- Why it's one script with no `jq` — [Why it's built this way](explanation-design.md)
