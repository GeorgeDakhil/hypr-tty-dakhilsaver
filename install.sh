#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PREFIX="${PREFIX:-$HOME/.local}"
CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
DATA_HOME="${XDG_DATA_HOME:-$HOME/.local/share}"
BIN_DIR="$PREFIX/bin"
CONFIG_DIR="$CONFIG_HOME/hypr-tty-dakhilsaver"
DATA_DIR="$DATA_HOME/hypr-tty-dakhilsaver"
OLD_DATA_DIR="$DATA_HOME/hypr-tty-screensaver"
HYPR_SNIPPET="$CONFIG_HOME/hypr/hypr-tty-dakhilsaver.conf"
HYPR_MAIN="$CONFIG_HOME/hypr/hyprland.conf"

install_file() {
  install -Dm755 "$ROOT/bin/$1" "$BIN_DIR/$1"
}

install_tte() {
  if command -v tte >/dev/null 2>&1; then
    return 0
  fi

  if [[ -x "$DATA_DIR/venv/bin/tte" ]]; then
    return 0
  fi

  if [[ -x "$OLD_DATA_DIR/venv/bin/tte" ]]; then
    mkdir -p "$DATA_DIR"
    cp -a "$OLD_DATA_DIR/venv" "$DATA_DIR/venv"
    return 0
  fi

  if ! command -v python3 >/dev/null 2>&1; then
    echo "python3 is required to install terminaltexteffects." >&2
    return 1
  fi

  echo "Installing terminaltexteffects into $DATA_DIR/venv"
  python3 -m venv "$DATA_DIR/venv"
  "$DATA_DIR/venv/bin/pip" install --upgrade pip
  "$DATA_DIR/venv/bin/pip" install terminaltexteffects
}

install_file dakhilsaver
install_file dakhilsaver-run

install -Dm644 "$ROOT/config/screensaver.txt" "$CONFIG_DIR/screensaver.txt"
sed "s|@DAKHILSAVER_BIN@|$BIN_DIR/dakhilsaver|g" "$ROOT/config/hyprland.conf" > "$HYPR_SNIPPET"

if [[ -f "$HYPR_MAIN" ]] && ! grep -Fq "source = ~/.config/hypr/hypr-tty-dakhilsaver.conf" "$HYPR_MAIN"; then
  printf '\nsource = ~/.config/hypr/hypr-tty-dakhilsaver.conf\n' >> "$HYPR_MAIN"
fi

if ! install_tte; then
  cat >&2 <<EOF

The launcher was installed, but terminaltexteffects was not.
Install it manually, then run dakhilsaver:

  pipx install terminaltexteffects

EOF
fi

cat <<EOF
Installed.

Command:
  dakhilsaver

Logo text:
  $CONFIG_DIR/screensaver.txt

Hyprland snippet:
  $HYPR_SNIPPET

Reload Hyprland with:
  hyprctl reload
EOF
