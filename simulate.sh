#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
if [[ -x .local/tools/bin/uv ]]; then export PATH="$PWD/.local/tools/bin:$PATH"; fi
# Only control the native launcher for this checkout, never an arbitrary listener.
case "${1:-}" in
  status|stop)
    port="${2:-8792}"
    [[ "$port" =~ ^[0-9]+$ ]] || { echo "Expected a TCP port." >&2; exit 2; }
    listener=$(lsof -nP -tiTCP:"$port" -sTCP:LISTEN 2>/dev/null || true)
    no_match() { echo "No matching workspace simulator on port $port." >&2; exit 1; }
    [[ "$listener" =~ ^[0-9]+$ ]] || no_match
    command_line=$(ps -ww -p "$listener" -o command=)
    [[ "$command_line" == "$PWD/rua/target/debug/hebbian-rua-server serve "* ]] || no_match
    [[ "$command_line" == *" --http-address 127.0.0.1:$port "* ]] || no_match
    launcher=$(ps -p "$listener" -o ppid= | tr -d ' ')
    [[ "$(ps -ww -p "$launcher" -o command=) " == *" simulator.py "* ]] || no_match
    lsof -nP -a -p "$launcher" -d cwd -Fn 2>/dev/null | grep -Fxq "n$PWD/experiments" || no_match
    echo "SO-101 simulator on http://127.0.0.1:$port (launcher $launcher)"
    if [[ "$1" == stop ]]; then
      kill -INT "$launcher"
      echo "Sent Ctrl-C to the launcher."
    fi
    exit 0
    ;;
esac
cd experiments
exec uv run --locked python simulator.py "$@"
