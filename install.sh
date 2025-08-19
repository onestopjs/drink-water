#!/bin/bash
set -euo pipefail

SYSD_USER_DIR="$HOME/.config/systemd/user"
SCRIPT="$HOME/drink-water.sh"
SERVICE="$SYSD_USER_DIR/drink-water.service"
TIMER="$SYSD_USER_DIR/drink-water.timer"

command -v systemctl >/dev/null || { echo "systemctl not found"; exit 1; }
if ! systemctl --user status >/dev/null 2>&1; then
  echo "⚠️ systemd user instance not active. Make sure you’re logged into a GUI session."
fi

cat > "$SCRIPT" <<'EOF'
#!/bin/bash
set -euo pipefail

export DBUS_SESSION_BUS_ADDRESS="unix:path=/run/user/$(id -u)/bus"
export DISPLAY="${DISPLAY:-:0}"

titles=("💧 Drink Water" "🚰 Hydration Break" "🥤 Stay Sharp, Hydrate!" "🌊 Refresh Yourself" "🫗 Time to Sip!")
title=${titles[$RANDOM % ${#titles[@]}]}

msgs=(
  "Time to hydrate!"
  "Take a sip of water."
  "Your body will thank you for drinking water."
  "Stay refreshed—drink some water!"
  "Hydration break: grab your bottle!"
  "Keep your mind sharp, drink water."
  "A little water goes a long way."
  "Pause and hydrate!"
  "Don’t forget to drink water!"
  "Water time!"
  "Stay cool, stay hydrated."
)
msg=${msgs[$RANDOM % ${#msgs[@]}]}

ok_labels=("Cheers! 🥤" "Hydrated! 💧" "Got it! 🌊" "Done! 🫗" "Thanks! 🚰")
ok_label=${ok_labels[$RANDOM % ${#ok_labels[@]}]}

if command -v zenity >/dev/null 2>&1; then
  zenity --info --title="$title" --text="$msg" --ok-label="$ok_label" --no-wrap --width=320
elif command -v notify-send >/dev/null 2>&1; then
  notify-send -t 0 -u critical -h boolean:resident:true -h int:transient:0 "$title" "$msg"
else
  echo "No zenity or notify-send available." >&2
  exit 1
fi
EOF
chmod +x "$SCRIPT"

mkdir -p "$SYSD_USER_DIR"

# Prompt for interval in minutes only
MINUTES=""
while true; do
  read -rp "How often should the hydration reminder pop up? (minutes, default: 20): " MINUTES
  MINUTES=${MINUTES:-20}
  if [[ "$MINUTES" =~ ^[1-9][0-9]*$ ]]; then
    break
  else
    echo "Please enter a positive integer (minutes)."
  fi
done
INTERVAL="${MINUTES}min"

cat > "$SERVICE" <<EOF
[Unit]
Description=Hydration reminder

[Service]
Type=oneshot
ExecStart=%h/drink-water.sh
EOF

cat > "$TIMER" <<EOF
[Unit]
Description=Hydration reminder every $MINUTES minutes

[Timer]
OnBootSec=5min
OnUnitActiveSec=$INTERVAL
Unit=drink-water.service

[Install]
WantedBy=timers.target
EOF

systemctl --user daemon-reload
systemctl --user enable --now drink-water.timer

systemctl --user start drink-water.service || true

echo "✅ Installed. The reminder will pop every 20 minutes."
if ! command -v zenity >/dev/null 2>&1; then
  echo "Tip: For stickier more annoying popups, install zenity"
fi
echo "Status: systemctl --user list-timers | grep drink-water"
