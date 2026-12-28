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

remove_legacy_c5_patch_manager
[ -f "$PLUGIN_DIR/$FILE" ] || { echo "ERROR: missing $PLUGIN_DIR/$FILE" >&2; exit 1; }
[ -d "$REPO/.git" ] || { echo "ERROR: repository not found: $REPO (this plugin is for the SBC in tunneled mode)" >&2; exit 1; }
[ -f "$CONFIG_DIR/$MAIN_CFG" ] || { echo "ERROR: $CONFIG_DIR/$MAIN_CFG not found" >&2; exit 1; }

# The section is in config/, linked by oc-plugin: the one of the versions before leaves my-printer.cfg
run_as_owner python3 "$SCRIPT_DIR/scripts/move_sections.py" "$CONFIG_DIR/my-printer.cfg" "$OC_ID" "$SECTION"
echo "$OC_ID installed."
