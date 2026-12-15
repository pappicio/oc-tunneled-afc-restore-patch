#!/usr/bin/env python3
"""Minimal, backup-first editor for Klipper/Moonraker style config files.

  cfgtool.py add-section FILE SECTION TAG       add an empty [SECTION] if missing
  cfgtool.py remove-section FILE SECTION TAG    remove every [SECTION] block (and only that)
  cfgtool.py ensure-include FILE INCLUDE TAG    make sure "[include INCLUDE]" is present (before SAVE_CONFIG)

A backup FILE.before-TAG-<timestamp> is written only when the file actually changes."""
import re
import shutil
import sys
import time
from pathlib import Path

HEADER = re.compile(r"^\s*\[([^\]]+)\]\s*(?:[#;].*)?$")


def sections(lines):
    starts = [(i, HEADER.match(l).group(1).strip()) for i, l in enumerate(lines) if HEADER.match(l)]
    return [(s, starts[n + 1][0] if n + 1 < len(starts) else len(lines), name) for n, (s, name) in enumerate(starts)]


def marker(lines):
    return next((i for i, l in enumerate(lines) if "SAVE_CONFIG" in l and l.lstrip().startswith("#*#")), None)


def insert_block(lines, block):
    at = marker(lines)
    if at is None:
        if lines and lines[-1].strip():
            lines.append("\n")
        return lines + block
    return lines[:at] + block + lines[at:]


def save(path, old, new, tag):
    if old == new:
        return
    if path.exists():
        stamp = time.strftime("%Y%m%d-%H%M%S")
        bak = Path("%s.before-%s-%s" % (path, tag, stamp))
        n = 1
        while bak.exists():
            bak = Path("%s.before-%s-%s-%d" % (path, tag, stamp, n))
            n += 1
        shutil.copy2(path, bak)
        print("Backup: %s" % bak)
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text("".join(new), encoding="utf-8")
    print("Updated: %s" % path)


def main():
    if len(sys.argv) != 5 or sys.argv[1] not in ("add-section", "remove-section", "ensure-include"):
        raise SystemExit(__doc__)
    cmd, path, arg, tag = sys.argv[1], Path(sys.argv[2]), sys.argv[3], sys.argv[4]
    old = path.read_text(encoding="utf-8").splitlines(keepends=True) if path.exists() else []
    if old and not old[-1].endswith("\n"):
        old[-1] += "\n"
    new = list(old)
    if cmd == "add-section":
        if not any(name == arg for _, _, name in sections(new)):
            new = insert_block(new, ["[%s]\n" % arg, "\n"])
    elif cmd == "remove-section":
        drop = set()
        for s, e, name in sections(new):
            if name == arg:
                drop.update(range(s, e))
        new = [l for i, l in enumerate(new) if i not in drop]
    else:
        wanted = "[include %s]" % arg
        if not any(l.strip() == wanted for l in new):
            new = insert_block(new, [wanted + "\n"])
    save(path, old, new, tag)


if __name__ == "__main__":
    main()
