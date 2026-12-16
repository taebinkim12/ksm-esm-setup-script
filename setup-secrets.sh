#!/bin/bash
# Writes config/Secrets.swift (not in git). Asks for each value. Typed keys are not shown on screen.
set -euo pipefail
cd "$(dirname "$0")"

out=config/Secrets.swift
if [ -f "$out" ]; then
    read -r -p "$out already exists. Replace it? (y/N) " yn
    [ "$yn" = "y" ] || exit 0
fi

read -r -s -p "KSM stream key (YouTube Studio > Default stream key): " ksm; echo
read -r -s -p "ESM stream key: " esm; echo
read -r -s -p "OBS WebSocket password (Enter if none): " obs; echo
read -r -s -p "ESM Zoom link (https://...zoom.us/j/...): " zoom; echo

esc() { printf '%s' "$1" | sed -e 's/\\/\\\\/g' -e 's/"/\\"/g'; }

cat > "$out" <<EOF
// Written by setup-secrets.sh. Not in git. Never commit this file.

enum Secrets {
    static let ksmStreamKey = "$(esc "$ksm")"
    static let esmStreamKey = "$(esc "$esm")"
    static let obsWebSocketPassword = "$(esc "$obs")"
    static let zoomJoinURL = "$(esc "$zoom")"
}
EOF
chmod 600 "$out"
echo "Saved $out. Now run ./build.sh"
