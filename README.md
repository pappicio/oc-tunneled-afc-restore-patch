# OpenCreator AFC Restore Patch

Tunneled only: runtime patch of AFC `restore_pos`, so a tool change no longer re-applies the saved X/Y.

> **Disclaimer:** use this plugin at your own risk. The author takes no responsibility for any damage to the printer,
> to prints, to property or to people caused by using it.

**Tunneled mode only** (`"tunneled": true`, `"soc": false` in `opencreator-plugin.json`): it runs on the SBC that hosts Klipper and Moonraker.

Loads as a Klipper extra (`[oc_afc_restore_patch]`) and, on `klippy:connect`, wraps AFC's `restore_pos`.

## What install does
- Links `oc_afc_restore_patch.py` into `~/klipper/klippy/extras/` and hides it from git status (`.git/info/exclude`).
- Adds a `klipper.service` drop-in (`oc-afc-restore-patch.conf`) that restores the link at every start, in case an update removed it.
- Has its section, `[oc_afc_restore_patch]`, in `config/oc_afc_restore_patch.cfg`, that `oc-plugin` links into the Klipper config. Until 1.0.3 it was in `my-printer.cfg`: the update takes it away from there, after a backup.
- Restarts `klipper`.

Uninstalling, or disabling it, takes module and section away together.

Needs the `AFC` Klipper object. If the old combined `oc_c5_patches` is installed, uninstall it first: the installer refuses otherwise.

All paths come from the installing user's `$HOME`. Set `OC_NO_RESTART=1` to skip the service restart.

## What it installs or checks

The OpenCreator plugins work together, so installing or updating any of them checks that these are present on both
machines, and installs the missing ones:

| Machine | Plugin | What it is for |
|---|---|---|
| Creator 5 (SoC) | [api-server](https://github.com/pappicio/api-server) | dashboard of the Creator, SoC / tunneled switch, sync with the SBC |
| SBC | [oc-plugin manager for SBC](https://github.com/pappicio/oc-plugin-manager-for-SBC-) | `oc-plugin` on the SBC: installs and starts its plugins |
| SBC | [oc-tunneled-mode-monitor](https://github.com/pappicio/oc-tunneled-mode-monitor) | dashboard of the SBC, SoC / tunneled switch, sync with the Creator |

The two machines find each other with OpenCreator's own link ([oc-plugin link](https://opencreatorcfw.github.io/cfw/rpi-klipper/link/)): mDNS is not needed any more. The plugins opencreator-mdns and oc-tunneled-mdns are removed when all the plugins on both machines are up to date.

For itself, this plugin also installs or checks:

- its section, in its own Klipper config

- **At install** it asks the IP address of the Creator (suggested when the two are linked), user `[opencreator]`,
  SSH port `[22]` and password.
- What is already there is updated only when its repository has a newer version; its settings stay. The password goes to `ssh` only and is not stored.
- **An update** asks for the other machine only if something is missing there or too old.
- If the other machine is off or the password is wrong, this plugin is installed all the same.
- During a print nothing of this is installed. To run the check later, from the plugin folder: `sh scripts/oc-peer.sh`
- **Uninstalling** removes only this plugin, never the ones in the table.
