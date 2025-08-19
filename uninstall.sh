#!/bin/bash
set -euo pipefail

SYSD_USER_DIR="$HOME/.config/systemd/user"
SCRIPT="$HOME/drink-water.sh"
SERVICE="$SYSD_USER_DIR/drink-water.service"
TIMER="$SYSD_USER_DIR/drink-water.timer"

if command -v systemctl >/dev/null; then
  systemctl --user stop drink-water.timer || true
  systemctl --user disable drink-water.timer || true
  systemctl --user stop drink-water.service || true
  systemctl --user disable drink-water.service || true
  systemctl --user daemon-reload || true
fi

rm -f "$SCRIPT" "$SERVICE" "$TIMER"

rmdir --ignore-fail-on-non-empty "$SYSD_USER_DIR"

echo "✅ Uninstalled drink-water reminder." 