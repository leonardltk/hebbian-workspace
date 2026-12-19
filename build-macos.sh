#!/bin/bash
# Run from any directory in the parent project. No changes to global Rust defaults.
set -euo pipefail
cd "$(dirname "$0")"
if [[ -x .local/tools/bin/uv ]]; then export PATH="$PWD/.local/tools/bin:$PATH"; fi
if [[ -x /opt/homebrew/opt/rustup/bin/rustup ]]; then
  export PATH="/opt/homebrew/opt/rustup/bin:$PATH"
fi
for tool in rustup protoc uv; do
  command -v "$tool" >/dev/null || { echo "Install $tool first. See README.md."; exit 1; }
done
export CARGO_INCREMENTAL=0 CARGO_PROFILE_DEV_DEBUG=0 CARGO_BUILD_JOBS="${CARGO_BUILD_JOBS:-5}"
export CC=/usr/bin/clang CXX=/usr/bin/clang++ UV_NO_ENV_FILE=1
cd rua
rustc --version
uv run --locked rua-dev setup
cargo build --locked -p livekit-cameras -p hebbian-rua-server -p hebbian-rua
for binary in hebbian-rua-server hebbian-rua-media rua; do
  test -x "target/debug/$binary" || { echo "Missing $binary"; exit 1; }
done
cd ../experiments
uv sync --locked
echo "Ready. Run ./simulate.sh from the parent checkout."
