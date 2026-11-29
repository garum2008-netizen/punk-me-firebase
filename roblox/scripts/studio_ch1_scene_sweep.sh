#!/usr/bin/env bash
# Runs acceptance verify (uncut mp4 + timed scene stills). Requires exactly one RobloxStudio.
set -euo pipefail
exec "$(cd "$(dirname "$0")" && pwd)/studio_verify_one_window.sh"