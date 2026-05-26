#!/usr/bin/env bash
set -euo pipefail

PREFIX="${PREFIX:-$HOME/.local}"
CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
DATA_HOME="${XDG_DATA_HOME:-$HOME/.local/share}"
HYPR_MAIN="$CONFIG_HOME/hypr/hyprland.conf"
SOURCE_LINE="source = ~/.config/hypr/hypr-tty-dakhilsaver.conf"
OLD_SOURCE_LINE="source = ~/.config/hypr/hypr-tty-screensaver.conf"

rm -f "$PREFIX/bin/dakhilsaver" "$PREFIX/bin/dakhilsaver-run"
rm -f "$PREFIX/bin/tty-saver" "$PREFIX/bin/tty-saver-run"
rm -f "$CONFIG_HOME/hypr/hypr-tty-dakhilsaver.conf"
rm -f "$CONFIG_HOME/hypr/hypr-tty-screensaver.conf"
rm -rf "$DATA_HOME/hypr-tty-dakhilsaver"
rm -rf "$DATA_HOME/hypr-tty-screensaver"

if [[ -f "$HYPR_MAIN" ]] && grep -Fq "$SOURCE_LINE" "$HYPR_MAIN"; then
  tmp="$(mktemp)"
  grep -Fv "$SOURCE_LINE" "$HYPR_MAIN" > "$tmp"
  cat "$tmp" > "$HYPR_MAIN"
  rm -f "$tmp"
fi

if [[ -f "$HYPR_MAIN" ]] && grep -Fq "$OLD_SOURCE_LINE" "$HYPR_MAIN"; then
  tmp="$(mktemp)"
  grep -Fv "$OLD_SOURCE_LINE" "$HYPR_MAIN" > "$tmp"
  cat "$tmp" > "$HYPR_MAIN"
  rm -f "$tmp"
fi

cat <<EOF
Uninstalled.

Kept your editable logo file, if present:
  $CONFIG_HOME/hypr-tty-dakhilsaver/screensaver.txt
EOF
