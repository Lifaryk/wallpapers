#!/bin/sh
set -e

SCRIPT_DIR="$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)"
BIN_DIR="$HOME/.local/bin"
WALL_BIN="$BIN_DIR/wall-switch"
SXHKD_CFG="$HOME/.config/sxhkd/sxhkdrc"
XINITRC="$HOME/.xinitrc"

mkdir -p "$BIN_DIR" "$(dirname "$SXHKD_CFG")"

if [ -f "$SCRIPT_DIR/wall-switch" ]; then
    cp "$SCRIPT_DIR/wall-switch" "$WALL_BIN"
    chmod +x "$WALL_BIN"
elif [ ! -x "$WALL_BIN" ]; then
    exit 1
fi

if ! grep -Fq "$WALL_BIN next" "$SXHKD_CFG" 2>/dev/null; then
    cat << EOF >> "$SXHKD_CFG"

super + w
    $WALL_BIN next

super + shift + w
    $WALL_BIN prev
EOF
fi

ensure_xinit_line() {
    line="$1"
    if [ ! -f "$XINITRC" ]; then
        printf '%s\nexec dwm\n' "$line" > "$XINITRC"
        return
    fi
    grep -Fq "$line" "$XINITRC" && return

    if grep -Eq '^[[:space:]]*exec[[:space:]]+' "$XINITRC"; then
        tmp_file="$(mktemp)"
        awk -v ins="$line" '
            !done && /^[[:space:]]*exec[[:space:]]+/ {
                print ins
                done = 1
            }
            { print }
        ' "$XINITRC" > "$tmp_file"
        mv "$tmp_file" "$XINITRC"
    else
        printf '%s\n' "$line" >> "$XINITRC"
    fi
}

ensure_xinit_line "pgrep -x sxhkd >/dev/null || sxhkd &"
ensure_xinit_line "$WALL_BIN next &"
