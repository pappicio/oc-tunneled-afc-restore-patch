#!/bin/sh
SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
# Other side (SoC / SBC), mDNS, API Server and Mode Monitor: asks, and installs only what is missing. Never fatal.
sh "$SCRIPT_DIR/scripts/oc-peer.sh" sbc --update || true
OC_NO_PEER=1; export OC_NO_PEER    # update.bash runs install.sh: done already
exec /bin/bash "$SCRIPT_DIR/update.bash" "$@"
