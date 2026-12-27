#!/bin/sh
if [ -d /usr/data/opencreator ]; then
    echo "ERROR: this is the printer, and this plugin is for the SBC."
    echo "On the printer: oc-plugin install https://github.com/pappicio/c5-patches"
    exit 1
fi
SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
# Other side (SoC / SBC), mDNS, API Server and Mode Monitor: asks, and installs only what is missing. Never fatal.
sh "$SCRIPT_DIR/scripts/oc-peer.sh" sbc || true
exec /bin/bash "$SCRIPT_DIR/install.bash" "$@"
