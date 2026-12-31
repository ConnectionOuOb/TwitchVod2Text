#!/usr/bin/env bash
# Compatibility wrapper. Prefer twitchvod2text.sh --subs.
set -euo pipefail
SCRIPT_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
exec "${SCRIPT_DIR}/twitchvod2text.sh" --subs "$@"
