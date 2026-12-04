#!/usr/bin/python3
"""Keep the five newest completed website backups."""

import argparse
from pathlib import Path

parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument(
    "--apply",
    action="store_true",
    help="Delete older backups. Without this option, preview only.",
)
args = parser.parse_args()

folder = Path("/var/backups/linux-operations-lab")
keep = 5

try:
    if folder.is_symlink() or not folder.is_dir():
        raise RuntimeError("Backup directory is missing or is a symlink.")

    backups = sorted(
        (p for p in folder.glob("website-*.tar.gz")
         if p.is_file() and not p.is_symlink()),
        key=lambda p: (p.stat().st_mtime_ns, p.name),
        reverse=True,
    )

    for number, backup in enumerate(backups):
        if number < keep:
            print(f"KEEP: {backup.name}")
        elif args.apply:
            backup.unlink()
            print(f"REMOVED: {backup.name}")
        else:
            print(f"WOULD REMOVE: {backup.name}")

    if args.apply:
        print("Retention complete.")
    else:
        print("Preview only. No files were deleted.")

except (OSError, RuntimeError) as error:
    parser.exit(1, f"ERROR: {error}\n")
