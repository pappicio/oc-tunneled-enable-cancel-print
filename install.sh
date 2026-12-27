#!/bin/sh
if [ -d /usr/data/opencreator ]; then
    echo "ERROR: this is the printer, and this plugin is for the SBC."
    echo "On the printer: oc-plugin install https://github.com/pappicio/oc-enable-cancel-print"
    exit 1
fi
# Other side (SoC / SBC), mDNS, API Server and Mode Monitor: asks, and installs only what is missing. Never fatal.
sh "$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)/scripts/oc-peer.sh" sbc "${1:-}" || true

# Removes leftovers of the old manual installer (oc_cancel_now_install.sh), if any.
L="$OC_KLIPPER_DIR/klippy/extras/oc_cancel_now.py"
if [ -L "$L" ]; then rm -f "$L" && echo "removed old link $L"; fi
for f in my-printer.cfg printer.base.cfg printer.my.macro.cfg; do
    C="$OC_CONFIG_DIR/$f"
    if [ -f "$C" ] && grep -q '^\[oc_cancel_now\]' "$C"; then
        sed -i '/^\[oc_cancel_now\]/d' "$C" && echo "removed old [oc_cancel_now] from $f"
    fi
done

# Hide the component from Moonraker's "untracked source files" anomaly
COMP='moonraker/components/oc_enable_cancel_print.py'
for M in "$OC_MOONRAKER_DIR" "$HOME/moonraker" /home/pi/moonraker /usr/data/moonraker; do
    [ -n "$M" ] && [ -f "$M/$COMP" ] || continue
    GD=$(git -C "$M" rev-parse --absolute-git-dir 2>/dev/null) || continue
    E="$GD/info/exclude"
    mkdir -p "$GD/info"
    if ! grep -qxF "$COMP" "$E" 2>/dev/null; then
        echo "$COMP" >> "$E" && echo "excluded $COMP in $M"
    fi
done

exit 0