# AFC Restore Patch (tunneled)

Tool changes with AFC: after the new head is picked up, the carriage does not go back to the X/Y saved before the change; the print's next move takes it where it has to go. Speed, feed rate and flow factors and absolute/relative modes are still restored. Pause, resume and errors are not changed.

> **Disclaimer**
>
> This plugin is provided "as is", without warranty of any kind, express or implied. Whoever installs or uses it does so entirely at
> their own risk and under their own full responsibility. To the maximum extent permitted by law, the author accepts no
> liability of any kind for any damage, loss or injury, direct or indirect, to the printer, to prints, to property, to data or
> to people, arising from installing it, using it or not being able to use it. By installing it you accept these terms.

```sh
oc-plugin install https://github.com/pappicio/oc-tunneled-afc-restore-patch
```

It is installed **on the SBC** and works in **tunneled mode**, where Klipper and Moonraker run on the SBC. In SoC mode they run on the printer: there the same is done by [oc-afc-restore-patch](https://github.com/pappicio/oc-afc-restore-patch). With both modes in use, install both.

## What it does

At a tool change AFC saves where the head was, changes head, and goes back to that point before the print goes on. The slicer
then sends its own move to the next point, so the trip back is done for nothing, over the print.

| After a tool change | Without the plugin | With the plugin |
|---|---|---|
| X/Y position before the change | goes back there | **does not**: the next move of the print starts from the docks |
| Z height before the change | goes back there | **does not**: the next move of the print sets it |
| Speed, speed factor (M220), flow factor (M221) | restored | restored |
| Absolute / relative coordinates and extrusion | restored | restored |
| Offsets of the new head | kept | kept |

Only this return is changed (`restore_pos` of AFC, when it is called with the offsets of a new head). Pause, resume, load, unload
and the recovery after an error go back to their position as always.

**What the print file must have.** The head stays where the change ended until the file moves it: after each tool change the
file must send X, Y and Z again, as slicers normally do. Extrusion must be relative (`M83`, OrcaSlicer's default): the plugin does not correct the E position after the purge. Hand-written G-code that counts on AFC to go back should
not be used with this plugin.

Nothing is written in AFC's files: the function is replaced in memory when Klipper starts.

Needs the `AFC` object of OpenCreator's Klipper.

## What install does

- `oc-plugin` links `oc_afc_restore_patch.py` into Klipper, and puts the link back at every start.
- Its section `[oc_afc_restore_patch]` is in `config/oc_afc_restore_patch.cfg`, linked into the Klipper config: nothing is written in `printer.cfg` or `my-printer.cfg`.
- Older versions had the section in `my-printer.cfg`: it is taken away from there, after a backup.
- Restarts Klipper.

Disabling or removing the plugin takes all of it away, and the printer works as before.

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
