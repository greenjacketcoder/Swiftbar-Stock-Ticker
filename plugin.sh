#!/bin/bash
# SPDX-License-Identifier: MIT
# Copyright (c) 2025 greenjacketcoder
# <xbar.title>Finnhub Stock Ticker (Multi-Symbol, No Extras)</xbar.title>
# <xbar.version>v1.4</xbar.version>
# <xbar.author>greenjacketcoder</xbar.author>
# <xbar.desc>One or more tickers, green if c > pc, red if c < pc. Finnhub /quote. ASCII-only output.</xbar.desc>
# <xbar.refreshTime>30s</xbar.refreshTime>

# Comma-separated symbols, e.g. "AAPL,MSFT,SPY". One menu-bar line per symbol;
# SwiftBar cycles through them. All symbols show together in the dropdown.
symbols="${SYMBOLS:-AAPL}"
token="${FINNHUB_TOKEN:-REPLACE_WITH_YOUR_FINNHUB_TOKEN}"

docs_url="https://github.com/greenjacketcoder/Swiftbar-Stock-Ticker/blob/main/docs/howto-configure.md"

if [[ -z "$token" || "$token" == "REPLACE_WITH_YOUR_FINNHUB_TOKEN" ]]; then
  echo "${symbols%%,*}: N/A | color=gray"
  echo "---"
  echo "Missing Finnhub token. Edit the token= line in this file."
  echo "(Shell env vars don't reach SwiftBar -- exporting FINNHUB_TOKEN in .zshrc won't work.)"
  echo "Setup guide | href=${docs_url}"
  exit 0
fi

# Normalize once: strip whitespace, uppercase.
symbols="$(printf '%s' "$symbols" | tr -d '[:space:]' | tr '[:lower:]' '[:upper:]')"
IFS=',' read -ra sym_list <<< "$symbols"

# Fetch every symbol at the same time: the network round-trip is nearly all of
# a refresh. The old response is deleted first so a failed fetch shows N/A, not
# the last price. --max-time keeps a dead network from hanging the menu bar.
for symbol in "${sym_list[@]}"; do
  [[ -z "$symbol" ]] && continue
  resp_body="/tmp/finnhub_quote_${symbol}.json"
  rm -f "$resp_body"
  curl -sS --max-time 8 -A 'Mozilla/5.0 (Macintosh; Intel Mac OS X) SwiftBar-Finnhub-Simple/1.4' \
    "https://finnhub.io/api/v1/quote?symbol=${symbol}&token=${token}" -o "$resp_body" 2>/dev/null &
done
wait

num='-?[0-9]+([.][0-9]+)?'
c_re="\"c\":($num)"; pc_re="\"pc\":($num)"; d_re="\"d\":($num)"; dp_re="\"dp\":($num)"
bar_lines=()
detail_lines=()

for symbol in "${sym_list[@]}"; do
  [[ -z "$symbol" ]] && continue
  resp_body="/tmp/finnhub_quote_${symbol}.json"

  if [[ ! -s "$resp_body" ]]; then
    bar_lines+=("${symbol}: N/A | color=gray")
    detail_lines+=("${symbol}: empty response (network down or timed out) | color=gray")
    continue
  fi

  body="$(<"$resp_body")"
  body="${body//$'\n'/}"

  if [[ "$body" == *'"error"'* ]]; then
    bar_lines+=("${symbol}: N/A | color=gray")
    detail_lines+=("${symbol}: ${body:0:200} | color=gray")
    continue
  fi

  c_val=""; pc_val=""; d_val=""; dp_val=""
  [[ "$body" =~ $c_re ]] && c_val="${BASH_REMATCH[1]}"
  [[ "$body" =~ $pc_re ]] && pc_val="${BASH_REMATCH[1]}"
  [[ "$body" =~ $d_re ]] && d_val="${BASH_REMATCH[1]}"
  [[ "$body" =~ $dp_re ]] && dp_val="${BASH_REMATCH[1]}"

  if [[ -z "$c_val" || -z "$pc_val" ]]; then
    bar_lines+=("${symbol}: N/A | color=gray")
    detail_lines+=("${symbol}: could not parse c/pc. Raw: ${body:0:120}... | color=gray")
    continue
  fi

  # One awk call does all the float work: missing d/dp are computed, and an
  # all-zero quote (Finnhub's answer for an unknown or delisted symbol) is
  # reported as "nodata" -- never as a $0.00 price.
  read -r c_txt pc_txt d_txt dp_txt color indicator <<< "$(awk -v c="$c_val" -v pc="$pc_val" -v d="$d_val" -v dp="$dp_val" 'BEGIN{
    if (c == 0 && pc == 0) { print "nodata"; exit }
    if (d == "") d = c - pc
    if (dp == "") dp = (pc == 0) ? 0 : (c - pc) / pc * 100
    color = "gray"; ind = ""
    if (c > pc) { color = "green"; ind = "UP" } else if (c < pc) { color = "red"; ind = "DOWN" }
    printf("$%.2f $%.2f %+.2f %+.2f%% %s %s\n", c, pc, d, dp, color, ind)
  }')"

  if [[ "$c_txt" == "nodata" ]]; then
    bar_lines+=("${symbol}: N/A | color=gray")
    detail_lines+=("${symbol}: no quote data (unknown or delisted symbol?) | color=gray")
    continue
  fi

  bar_lines+=("${symbol}: ${c_txt}${indicator:+ $indicator} | color=${color}")
  detail_lines+=("${symbol}  ${c_txt}${indicator:+ $indicator}  prev ${pc_txt}  ${d_txt} (${dp_txt}) | color=${color}")
done

# Fail-soft even on a fully empty symbol list.
if [[ ${#bar_lines[@]} -eq 0 ]]; then
  bar_lines+=("SYMBOLS: N/A | color=gray")
  detail_lines+=("No symbols configured. Edit the symbols= line in this file. | color=gray")
fi

for line in "${bar_lines[@]}"; do echo "$line"; done
echo "---"
for line in "${detail_lines[@]}"; do echo "$line"; done
echo "Saved responses: /tmp/finnhub_quote_<SYMBOL>.json | color=gray"
echo "Source: Finnhub /quote | color=gray"
echo "Setup guide | href=${docs_url}"
