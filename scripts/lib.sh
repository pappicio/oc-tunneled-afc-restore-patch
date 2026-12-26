# Shared helpers, sourced by every script of the plugin. Tunneled mode only: everything here runs on the SBC.
# Paths come from the owner's $HOME; nothing is hard-coded to /home/pi.
# Test/override env: OC_OWNER, OC_HOME, OC_SYSTEMD_DIR, OC_NO_RESTART=1.
OC_ID="${OC_ID:-plugin}"

if [ "$(id -u)" -eq 0 ]; then
    OWNER="${OC_OWNER:-${SUDO_USER:-}}"
    if [ -z "$OWNER" ] || [ "$OWNER" = root ]; then
        echo "ERROR: cannot tell which user owns Klipper (run it from your user, or set OC_OWNER)." >&2
        exit 1
    fi
    SUDO=""
else
    OWNER="$(id -un)"
    SUDO="sudo"
fi
OWNER_HOME="${OC_HOME:-$(getent passwd "$OWNER" | cut -d: -f6)}"
[ -n "$OWNER_HOME" ] && [ -d "$OWNER_HOME" ] || { echo "ERROR: home directory of $OWNER not found." >&2; exit 1; }

LIB_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
PLUGIN_DIR="$(dirname "$LIB_DIR")"
CONFIG_DIR="$OWNER_HOME/printer_data/config"
KLIPPER_DIR="$OWNER_HOME/klipper"
MOONRAKER_DIR="$OWNER_HOME/moonraker"
SYSTEMD_DIR="${OC_SYSTEMD_DIR:-/etc/systemd/system}"

sudo_write() { $SUDO tee "$1" >/dev/null; }

run_as_owner() {
    if [ "$(id -u)" -eq 0 ]; then runuser -u "$OWNER" -- "$@"; else "$@"; fi
}

# Remove only the obsolete combined C5 patch manager and its old Klipper hooks.
# The current per-plugin drop-ins are deliberately not touched.
remove_legacy_c5_patch_manager() {
    local unit
    for unit in c5-patch-links.service oc-c5-patch-links.service c5-patch-links-clean.service c5-patch-links.timer; do
        $SUDO systemctl disable --now "$unit" 2>/dev/null || true
        $SUDO rm -f "$SYSTEMD_DIR/$unit"
        $SUDO rm -f "$SYSTEMD_DIR/$(basename "$unit").wants" 2>/dev/null || true
    done
    $SUDO rm -f \
        "$SYSTEMD_DIR/klipper.service.d/c5-patches.conf" \
        "$SYSTEMD_DIR"/klipper.service.d/c5-patches.conf.before-* \
        "$SYSTEMD_DIR/c5-patch-links-clean.service.before-*"
    $SUDO systemctl daemon-reload
}

# link_file SRC DST REPO EXCLUDE_ENTRY: idempotent symlink DST -> SRC, hidden from the repo's git status.
link_file() {
    local src="$1" dst="$2" repo="$3" exclude="$4" cur
    [ -d "$repo/.git" ] || { echo "ERROR: git repository not found: $repo" >&2; return 1; }
    [ -f "$src" ] || { echo "ERROR: plugin file missing: $src" >&2; return 1; }
    mkdir -p "$repo/.git/info" "$(dirname "$dst")"
    touch "$repo/.git/info/exclude"
    if [ -L "$dst" ]; then
        cur="$(readlink "$dst")"
        if [ "$cur" != "$src" ]; then
            case "$cur" in
                */oc_c5_patches/*|*/c5_patches/*) ;;        # link left by the old combined package
                *) if ! { [ ! -e "$cur" ] && [ "$(basename "$cur")" = "$(basename "$src")" ]; }; then
                       echo "ERROR: unexpected existing link: $dst -> $cur" >&2
                       return 1
                   fi ;;
            esac
            rm -f "$dst"
        fi
    elif [ -e "$dst" ]; then
        echo "ERROR: $dst exists and is not a symlink" >&2
        return 1
    fi
    [ -L "$dst" ] || ln -s "$src" "$dst"
    grep -qxF "$exclude" "$repo/.git/info/exclude" || echo "$exclude" >> "$repo/.git/info/exclude"
    echo "OK: $dst"
}

# unlink_file SRC DST REPO EXCLUDE_ENTRY: removes only our own link and our own exclude line.
unlink_file() {
    local src="$1" dst="$2" repo="$3" exclude="$4" ex="$3/.git/info/exclude"
    if [ -L "$dst" ] && [ "$(readlink "$dst")" = "$src" ]; then
        rm -f "$dst"
        echo "Removed link: $dst"
    fi
    if [ -f "$ex" ] && grep -qxF "$exclude" "$ex"; then
        grep -vxF "$exclude" "$ex" > "$ex.tmp" || true
        cat "$ex.tmp" > "$ex"
        rm -f "$ex.tmp"
    fi
}

# write_dropin SERVICE: re-link our files at every start of SERVICE (a git update can drop untracked links).
write_dropin() {
    local d="$SYSTEMD_DIR/$1.service.d"
    $SUDO mkdir -p "$d"
    printf '[Service]\nExecStartPre=-/bin/bash %s/scripts/link.sh\n' "$PLUGIN_DIR" | sudo_write "$d/$OC_ID.conf"
    echo "Drop-in: $d/$OC_ID.conf"
}

remove_dropin() {
    $SUDO rm -f "$SYSTEMD_DIR/$1.service.d/$OC_ID.conf"
    $SUDO rmdir "$SYSTEMD_DIR/$1.service.d" 2>/dev/null || true
}
