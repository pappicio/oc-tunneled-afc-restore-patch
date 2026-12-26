#!/bin/bash
set -euo pipefail

OC_ID="oc-afc-restore-patch"
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/scripts/lib.sh"

FILE="oc_afc_restore_patch.py"
REPO="$KLIPPER_DIR"
DST_REL="klippy/extras/oc_afc_restore_patch.py"
SERVICE="klipper"
MAIN_CFG="printer.cfg"
CFG_FILE="my-printer.cfg"
SECTION="oc_afc_restore_patch"

[ ! -f "$CONFIG_DIR/$CFG_FILE" ] || run_as_owner python3 "$SCRIPT_DIR/scripts/cfgtool.py" remove-section "$CONFIG_DIR/$CFG_FILE" "$SECTION" "$OC_ID"
echo "$OC_ID removed. The shared [include my-printer.cfg] line was left in place."
