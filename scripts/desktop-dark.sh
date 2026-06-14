#!/usr/bin/env bash
set -euo pipefail
project_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$project_dir"
NEXTFILES_DESKTOP_DARK_MODE=1 ~/.local/bin/clickable desktop --arch amd64
