#!/usr/bin/env bash
# Install or remove the bundled Modern-Slick GTK theme and configure LightDM.
set -euo pipefail

THEME_NAME="Modern-Slick"
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
SOURCE_DIR="$SCRIPT_DIR/themes/$THEME_NAME"
DEST_DIR="/usr/share/themes/$THEME_NAME"
CONFIG="/etc/lightdm/slick-greeter.conf"

usage() {
  echo "Usage: sudo $0 [install|uninstall]" >&2
}

if [[ ${EUID} -ne 0 ]]; then
  echo "Please run this script as root (for example: sudo $0 install)." >&2
  exit 1
fi

ACTION="${1:-install}"
if [[ $# -gt 1 || ( "$ACTION" != install && "$ACTION" != uninstall ) ]]; then
  usage
  exit 2
fi

set_theme_setting() {
  local wanted="$1"
  mkdir -p "$(dirname "$CONFIG")"
  python3 - "$CONFIG" "$wanted" <<'PY'
from pathlib import Path
import sys

path = Path(sys.argv[1])
value = sys.argv[2]
text = path.read_text() if path.exists() else ""
lines = text.splitlines()
result = []
inside = False
found_section = False
found_key = False

for line in lines:
    stripped = line.strip()
    if stripped.startswith("[") and stripped.endswith("]"):
        if inside and not found_key:
            result.append(f"theme-name={value}")
            found_key = True
        inside = stripped[1:-1].strip().lower() == "greeter"
        found_section |= inside
        result.append(line)
        continue
    if inside and stripped and not stripped.startswith(("#", ";")) and stripped.split("=", 1)[0].strip() == "theme-name":
        if not found_key:
            result.append(f"theme-name={value}")
            found_key = True
        continue
    result.append(line)

if inside and not found_key:
    result.append(f"theme-name={value}")
    found_key = True
if not found_section:
    if result and result[-1] != "":
        result.append("")
    result.extend(("[Greeter]", f"theme-name={value}"))

path.write_text("\n".join(result).rstrip() + "\n")
PY
}

case "$ACTION" in
  install)
    if [[ ! -f "$SOURCE_DIR/gtk-3.0/gtk.css" ]]; then
      echo "Theme files not found: $SOURCE_DIR" >&2
      exit 1
    fi
    if [[ -e "$CONFIG" && ! -e "$CONFIG.pre-modern-slick" ]]; then
      cp -a "$CONFIG" "$CONFIG.pre-modern-slick"
    fi
    install -d -m 0755 "$DEST_DIR/gtk-3.0"
    install -m 0644 "$SOURCE_DIR/gtk-3.0/gtk.css" "$DEST_DIR/gtk-3.0/gtk.css"
    set_theme_setting "$THEME_NAME"
    echo "Modern-Slick installed. Restart LightDM (this will end the current graphical session) to apply it."
    ;;
  uninstall)
    rm -rf -- "$DEST_DIR"
    if [[ -f "$CONFIG.pre-modern-slick" ]]; then
      mv -- "$CONFIG.pre-modern-slick" "$CONFIG"
    else
      echo "No installer backup found; leaving $CONFIG unchanged." >&2
    fi
    echo "Modern-Slick removed. Restart LightDM to apply the restored configuration."
    ;;
esac
