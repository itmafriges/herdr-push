#!/bin/sh
PASS=0; FAIL=0
assert() { if [ "$1" = "$2" ]; then PASS=$((PASS+1)); echo "  pass: $3"; else FAIL=$((FAIL+1)); echo "  FAIL: $3"; fi; }
echo "herdr-push tests"
echo "1. exits cleanly with no HERDR_RELAY"
HERDR_RELAY="" HERDR_PLUGIN_EVENT_JSON='{}' sh on_event.sh 2>/dev/null; assert "$?" "0" "exit 0"
echo "2. test.sh fails gracefully without HERDR_RELAY"
OUTPUT=$(HERDR_RELAY="" HERDR_PLUGIN_CONFIG_DIR="/nonexistent" sh test.sh 2>&1)
echo "$OUTPUT" | grep -q "HERDR_RELAY not set" && { PASS=$((PASS+1)); echo "  pass: helpful error"; } || { FAIL=$((FAIL+1)); echo "  FAIL: no error msg"; }
echo "3. .env loading"
T=$(mktemp -d); echo 'HERDR_RELAY=http://test' > "$T/.env"
HERDR_RELAY="" HERDR_PLUGIN_CONFIG_DIR="$T" HERDR_PLUGIN_EVENT_JSON='{"data":{"pane_id":"x","agent_status":"idle","agent":"t","cwd":"/tmp"}}' sh on_event.sh 2>/dev/null
assert "$?" "0" ".env loads"; rm -rf "$T"
echo "4. relay URL carrying ?token= keeps /push as the path"
SHIM=$(mktemp -d); CAPTURE="$SHIM/url"
cat > "$SHIM/curl" <<'STUB'
#!/bin/sh
for arg in "$@"; do
    case "$arg" in http://*|https://*) printf '%s' "$arg" > "$CURL_CAPTURE" ;; esac
done
STUB
chmod +x "$SHIM/curl"
CURL_CAPTURE="$CAPTURE" PATH="$SHIM:$PATH" \
    HERDR_RELAY="ws://relay.test:8375?token=SEKRET" \
    HERDR_PLUGIN_EVENT_JSON='{"data":{"pane_id":"x","agent_status":"blocked","agent":"t","cwd":"/tmp"}}' \
    sh on_event.sh 2>/dev/null
GOT=$(cat "$CAPTURE" 2>/dev/null); rm -rf "$SHIM"
case "$GOT" in
    http://relay.test:8375/push\?d=*) PASS=$((PASS+1)); echo "  pass: path is /push" ;;
    *) FAIL=$((FAIL+1)); echo "  FAIL: got '$GOT'" ;;
esac
case "$GOT" in
    *"&token=SEKRET") PASS=$((PASS+1)); echo "  pass: token kept as its own param" ;;
    *) FAIL=$((FAIL+1)); echo "  FAIL: token not preserved in '$GOT'" ;;
esac

echo "5. relay URL with no query string is unchanged"
SHIM=$(mktemp -d); CAPTURE="$SHIM/url"
cat > "$SHIM/curl" <<'STUB'
#!/bin/sh
for arg in "$@"; do
    case "$arg" in http://*|https://*) printf '%s' "$arg" > "$CURL_CAPTURE" ;; esac
done
STUB
chmod +x "$SHIM/curl"
CURL_CAPTURE="$CAPTURE" PATH="$SHIM:$PATH" \
    HERDR_RELAY="wss://relay.example.com" \
    HERDR_PLUGIN_EVENT_JSON='{"data":{"pane_id":"x","agent_status":"idle","agent":"t","cwd":"/tmp"}}' \
    sh on_event.sh 2>/dev/null
GOT=$(cat "$CAPTURE" 2>/dev/null); rm -rf "$SHIM"
case "$GOT" in
    https://relay.example.com/push\?d=*) PASS=$((PASS+1)); echo "  pass: wss upgraded, no stray &" ;;
    *) FAIL=$((FAIL+1)); echo "  FAIL: got '$GOT'" ;;
esac

echo ""; echo "Results: $PASS passed, $FAIL failed"
[ "$FAIL" -eq 0 ] && exit 0 || exit 1
