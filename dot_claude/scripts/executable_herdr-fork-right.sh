#!/bin/bash
# Fork the current Claude Code session into a new pane to the right in the
# Herdr Mac app. Does nothing unless this session runs in a Herdr app pane.
#
# The split waits in the background until this session's turn ends: a fork
# copies the transcript as it is, so forking mid-turn leaves the copy ending
# on an interrupted tool call.
set -euo pipefail

skip() { echo "fork-right: not forking: $*"; exit 0; }

[ -n "${CLAUDE_CODE_SESSION_ID:-}" ] || skip "no CLAUDE_CODE_SESSION_ID (not inside Claude Code)"
[ -n "${HC_TERMINAL_ID:-}" ] || skip "no HC_TERMINAL_ID (not in a herdr core terminal)"
command -v herdr-app >/dev/null || skip "herdr-app is not installed"
command -v hc >/dev/null || skip "hc is not installed"

# herdr core also hosts terminals the app does not show; only a terminal with
# a pane in the open app window counts.
pane=$(herdr-app ls 2>/dev/null | /usr/bin/python3 -c '
import json, sys
term = sys.argv[1]
try:
    spaces = json.load(sys.stdin)["spaces"]
except Exception:
    sys.exit(0)
for s in spaces:
    for t in s["tabs"]:
        for x in t["terminals"]:
            if x.get("terminal") == term and x.get("pane"):
                print(x["pane"])
                sys.exit(0)
' "$HC_TERMINAL_ID") || true
[ -n "$pane" ] || skip "terminal $HC_TERMINAL_ID has no pane in the Herdr app window"

log="${TMPDIR:-/tmp}/herdr-fork-right.log"
# herdr-app starts argv without a login shell, so version managers like nvm
# never load and a different node can win on PATH. Keychain items trust
# specific binaries, so MCP servers would then prompt for the keychain password.
# Passing this session's PATH keeps the fork on the same tools.
args=$(/usr/bin/python3 -c '
import json, sys
print(json.dumps({"direction": "right", "pane": sys.argv[1],
                  "argv": ["/usr/bin/env", "PATH=" + sys.argv[3], "claude",
                           "--resume", sys.argv[2], "--fork-session"]}))
' "$pane" "$CLAUDE_CODE_SESSION_ID" "$PATH")

# The short sleep lets the session report "working" before hc wait checks it.
nohup /bin/bash -c '
  sleep 3
  hc wait "$1" >/dev/null 2>&1 || true
  herdr-app do pane.split "$2"
' _ "$HC_TERMINAL_ID" "$args" >"$log" 2>&1 </dev/null &
disown

echo "fork-right: forking session $CLAUDE_CODE_SESSION_ID into a pane right of $pane once this turn ends (log: $log)"
