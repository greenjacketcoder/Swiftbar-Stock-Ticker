#!/bin/bash
# SPDX-License-Identifier: MIT
# Copyright (c) 2025 greenjacketcoder
# <xbar.title>Finnhub Stock Ticker (Multi-Symbol, No Extras)</xbar.title>
# <xbar.version>v1.3</xbar.version>
# <xbar.author>greenjacketcoder</xbar.author>
# <xbar.desc>One or more tickers, green if c > pc, red if c < pc. Finnhub /quote. ASCII-only output.</xbar.desc>
# <xbar.refreshTime>30s</xbar.refreshTime>

# Comma-separated symbols, e.g. "AAPL,MSFT,SPY". One menu-bar line per symbol;
# SwiftBar cycles through them. All symbols show together in the dropdown.
symbols="${SYMBOLS:-AAPL}"
token="${FINNHUB_TOKEN:-REPLACE_WITH_YOUR_FINNHUB_TOKEN}"

docs_url="https://github.com/greenjacketcoder/Swift-Bar-Stock-Ticker/blob/main/docs/howto-configure.md"

if [[ -z "$token" || "$token" == "REPLACE_WITH_YOUR_FINNHUB_TOKEN" ]]; then
  echo "${symbols%%,*}: N/A | color=gray"
  echo "---"
  echo "Missing Finnhub token. Edit the token= line in this file."
  echo "(Shell env vars don't reach SwiftBar -- exporting FINNHUB_TOKEN in .zshrc won't work.)"
  echo "Setup guide | href=${docs_url}"
  exit 0
fi

num_re='^-?[0-9]+([.][0-9]+)?$'
bar_lines=()
detail_lines=()

IFS=',' read -ra sym_list <<< "$symbols"
for symbol in "${sym_list[@]}"; do
  symbol="$(printf '%s' "$symbol" | tr -d '[:space:]' | tr '[:lower:]' '[:upper:]')"
  [[ -z "$symbol" ]] && continue

  url="https://finnhub.io/api/v1/quote?symbol=${symbol}&token=${token}"
  resp_body="/tmp/finnhub_quote_${symbol}.json"

  curl -sS -A 'Mozilla/5.0 (Macintosh; Intel Mac OS X) SwiftBar-Finnhub-Simple/1.3' "$url" -o "$resp_body" 2>/dev/null || true

  if [[ ! -s "$resp_body" ]]; then
    bar_lines+=("${symbol}: N/A | color=gray")
    detail_lines+=("${symbol}: empty response. See ${resp_body} | color=gray")
    continue
  fi

  if grep -q '"error"' "$resp_body"; then
    err="$(tr -d '\n' < "$resp_body" | cut -c1-200)"
    bar_lines+=("${symbol}: N/A | color=gray")
    detail_lines+=("${symbol}: ${err} | color=gray")
    continue
  fi

  c_val="$(grep -oE '\"c\":[+-]?[0-9]+(\.[0-9]+)?' "$resp_body" | head -n1 | sed 's/.*://')"
  pc_val="$(grep -oE '\"pc\":[+-]?[0-9]+(\.[0-9]+)?' "$resp_body" | head -n1 | sed 's/.*://')"
  d_val="$(grep -oE '\"d\":[+-]?[0-9]+(\.[0-9]+)?' "$resp_body" | head -n1 | sed 's/.*://')"
  dp_val="$(grep -oE '\"dp\":[+-]?[0-9]+(\.[0-9]+)?' "$resp_body" | head -n1 | sed 's/.*://')"

  if ! [[ "$c_val" =~ $num_re && "$pc_val" =~ $num_re ]]; then
    bar_lines+=("${symbol}: N/A | color=gray")
    detail_lines+=("${symbol}: could not parse c/pc. Raw: $(tr -d '\n' < "$resp_body" | cut -c1-120)... | color=gray")
    continue
  fi

  # Finnhub returns an all-zero quote for unknown/delisted symbols. That is
  # "no data", not a $0.00 price -- never show it as one.
  if awk -v c="$c_val" -v pc="$pc_val" 'BEGIN{ exit !(c == 0 && pc == 0) }'; then
    bar_lines+=("${symbol}: N/A | color=gray")
    detail_lines+=("${symbol}: no quote data (unknown or delisted symbol?) | color=gray")
    continue
  fi

  if ! [[ "$d_val" =~ $num_re ]]; then
    d_val="$(awk -v c="$c_val" -v pc="$pc_val" 'BEGIN{printf("%.6f", c - pc)}')"
  fi
  if ! [[ "$dp_val" =~ $num_re ]]; then
    dp_val="$(awk -v c="$c_val" -v pc="$pc_val" 'BEGIN{ if (pc==0) printf("0"); else printf("%.6f", (c - pc)/pc*100) }')"
  fi

  c_txt="$(awk -v x="$c_val" 'BEGIN{printf("$%.2f", x)}')"
  pc_txt="$(awk -v x="$pc_val" 'BEGIN{printf("$%.2f", x)}')"
  d_txt="$(awk -v x="$d_val" 'BEGIN{printf("%+.2f", x)}')"
  dp_txt="$(awk -v x="$dp_val" 'BEGIN{printf("%+.2f%%", x)}')"

  cmp="$(awk -v c="$c_val" -v pc="$pc_val" 'BEGIN{print (c>pc)?1:((c<pc)?-1:0)}')"
  color="gray"; indicator=""
  if [[ "$cmp" == "1" ]]; then color="green"; indicator="UP"; fi
  if [[ "$cmp" == "-1" ]]; then color="red"; indicator="DOWN"; fi

  bar_lines+=("${symbol}: ${c_txt} ${indicator} | color=${color}")
  detail_lines+=("${symbol}  ${c_txt} ${indicator}  prev ${pc_txt}  ${d_txt} (${dp_txt}) | color=${color}")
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
