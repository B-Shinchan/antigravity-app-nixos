#!/usr/bin/env bash
set -euo pipefail

repo=$(pwd)
result=$(realpath "${1:-./result}")
mkdir -p "$repo/.cache"
check_home=$(mktemp -d "$repo/.cache/runtime-home.XXXXXX")
trap 'rm -rf "$check_home"' EXIT

echo "Checking launcher existence and permissions..."
test -x "$result/bin/antigravity-app"
test -x "$result/bin/antigravity-hub"

echo "Checking package version..."
expected=$(nix eval --raw .#packages.x86_64-linux.default.version)
echo "Expected version: $expected"

if command -v xvfb-run >/dev/null 2>&1 && command -v dbus-run-session >/dev/null 2>&1; then
  echo "Running headless startup smoke test for v$expected..."
  python3 - "$result/bin/antigravity-app" "$check_home" "$repo/tests/dbus-session.conf" "$expected" <<'PY'
import os
import select
import signal
import subprocess
import sys
import time

binary, home, dbus_conf, expected = sys.argv[1:5]
env = os.environ.copy()
env.update(
    HOME=home,
    XDG_CONFIG_HOME=f"{home}/config",
    XDG_CACHE_HOME=f"{home}/cache",
    XDG_DATA_HOME=f"{home}/data",
)
cmd = [
    "xvfb-run",
    "-a",
    "dbus-run-session",
    f"--config-file={dbus_conf}",
    "--",
    binary,
    "--disable-gpu",
    f"--user-data-dir={home}/profile",
]
proc = subprocess.Popen(
    cmd,
    env=env,
    stdout=subprocess.PIPE,
    stderr=subprocess.STDOUT,
    text=True,
    bufsize=1,
    start_new_session=True,
)
saw_version = False
saw_ready = False
lines = []
deadline = time.monotonic() + 30
try:
    while time.monotonic() < deadline:
        ready, _, _ = select.select([proc.stdout], [], [], 0.5)
        if ready:
            line = proc.stdout.readline()
            if not line:
                break
            text = line.rstrip()
            lines.append(text)
            print(f"[app] {text}", flush=True)
            if f"Starting app (v{expected})" in text:
                saw_version = True
            if "Host bridge server listening on" in text or "Loading Hub window URL:" in text:
                saw_ready = True
            if saw_version and saw_ready:
                break
        if proc.poll() is not None:
            break
finally:
    try:
        os.killpg(proc.pid, signal.SIGTERM)
        proc.wait(timeout=5)
    except (ProcessLookupError, subprocess.TimeoutExpired):
        try:
            os.killpg(proc.pid, signal.SIGKILL)
        except ProcessLookupError:
            pass

if not (saw_version and saw_ready):
    print("Headless smoke test did not observe expected startup markers.", file=sys.stderr)
    sys.exit(1)
PY
else
  echo "Skipping headless startup smoke test (xvfb-run or dbus-run-session not installed)."
fi

echo "Runtime check passed successfully."
