#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
if [[ -x .local/tools/bin/uv ]]; then export PATH="$PWD/.local/tools/bin:$PATH"; fi
./simulate.sh status "${SIM_PORT:-8792}"
export RUA_API_URL="http://127.0.0.1:${SIM_PORT:-8792}" RUA_ROBOT='' RUA_API_TOKEN=''
cd hackathon
# Pass only the workspace API key to the standalone client. Never source a dotenv file.
exec uv run --locked python - "$@" <<'PY'
import os
import sys
from pathlib import Path
from dotenv import dotenv_values

path = Path("../.env")
if path.is_file() and not path.is_symlink():
    key = dotenv_values(path, interpolate=False).get("OPENAI_API_KEY")
    if key:
        os.environ["OPENAI_API_KEY"] = key
os.execv(sys.executable, [sys.executable, "agent.py", "--simulate", *sys.argv[1:]])
PY
