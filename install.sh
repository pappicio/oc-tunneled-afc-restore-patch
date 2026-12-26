#!/bin/sh
SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
# Other side (SoC / SBC), mDNS, API Server and Mode Monitor: asks, and installs only what is missing. Never fatal.
sh "$SCRIPT_DIR/scripts/oc-peer.sh" sbc || true
exec /bin/bash "$SCRIPT_DIR/install.bash" "$@"
