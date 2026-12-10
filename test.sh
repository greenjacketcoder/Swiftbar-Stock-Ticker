#!/bin/bash
# Self-check: runs plugin.sh against a fake curl, so it needs no network or token.
# Usage: ./test.sh [path/to/plugin.sh]
plugin="${1:-$(dirname "$0")/plugin.sh}"
stub="$(mktemp -d)"
trap 'rm -rf "$stub"' EXIT
cat > "$stub/curl" <<'STUB'
#!/bin/bash
while [[ $# -gt 0 ]]; do
  case "$1" in -o) out="$2"; shift ;; http*) url="$1" ;; esac
  shift
done
sleep "${FAKE_LATENCY:-0}"
case "$url" in
  *symbol=UP\&*)   echo '{"c":227.63,"d":3.53,"dp":1.5752,"h":228,"l":224,"o":225,"pc":224.1,"t":1}' > "$out" ;;
  *symbol=DOWN\&*) echo '{"c":10,"d":null,"dp":null,"h":0,"l":0,"o":0,"pc":12.5,"t":1}' > "$out" ;;
  *symbol=FLAT\&*) echo '{"c":5,"d":0,"dp":0,"pc":5}' > "$out" ;;
  *symbol=ZERO\&*) echo '{"c":0,"d":null,"dp":null,"h":0,"l":0,"o":0,"pc":0,"t":0}' > "$out" ;;
  *symbol=ERR\&*)  echo '{"error":"Invalid API key"}' > "$out" ;;
  *) exit 6 ;;  # OFFLINE: no response, no file
esac
STUB
chmod +x "$stub/curl"

echo '{"c":999,"pc":1}' > /tmp/finnhub_quote_OFFLINE.json   # stale file from an earlier refresh
out="$(PATH="$stub:$PATH" FINNHUB_TOKEN=x SYMBOLS=" up, down,FLAT,zero,ERR,offline," /bin/bash "$plugin")"

fail=0
expect() { grep -qxF -- "$1" <<< "$out" || { echo "MISSING: $1"; fail=1; }; }
expect 'UP: $227.63 UP | color=green'
expect 'UP  $227.63 UP  prev $224.10  +3.53 (+1.58%) | color=green'
expect 'DOWN: $10.00 DOWN | color=red'
expect 'DOWN  $10.00 DOWN  prev $12.50  -2.50 (-20.00%) | color=red'
expect 'FLAT: $5.00 | color=gray'
expect 'ZERO: N/A | color=gray'
expect 'ZERO: no quote data (unknown or delisted symbol?) | color=gray'
expect 'ERR: {"error":"Invalid API key"} | color=gray'
expect 'OFFLINE: N/A | color=gray'
[[ "$(PATH="$stub:$PATH" FINNHUB_TOKEN= SYMBOLS=UP /bin/bash "$plugin" | head -n1)" == 'UP: N/A | color=gray' ]] || { echo "MISSING: no-token N/A"; fail=1; }
[[ $fail -eq 0 ]] && echo "ok" || { echo "--- output ---"; echo "$out"; exit 1; }
