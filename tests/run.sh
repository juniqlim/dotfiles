#!/bin/bash

set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"

"$ROOT_DIR/tests/unit/setup-launchd_test.sh"
"$ROOT_DIR/tests/unit/run-once-per-day_test.sh"
"$ROOT_DIR/tests/unit/sync_test.sh"
python3 "$ROOT_DIR/tests/unit/merge-session_test.py"
"$ROOT_DIR/tests/integration/setup-launchd_integration.sh"
"$ROOT_DIR/tests/integration/sync-sessions_integration.sh"
"$ROOT_DIR/tests/integration/install_integration.sh"
