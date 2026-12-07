#!/usr/bin/python3
"""Export the newest completed website backup for download."""

import hashlib
import os
from pathlib import Path
import pwd
import re
import shutil
import socket
import tempfile


def digest(stream):
    result = hashlib.sha256()
    for block in iter(lambda: stream.read(1024 * 1024), b""):
        result.update(block)
    return result.hexdigest()


def main():
    if os.geteuid() != 0:
        raise RuntimeError("Run this script with sudo.")

    source_dir = Path("/var/backups/linux-operations-lab")
    account = pwd.getpwnam("aramesh")
    hostname = socket.gethostname().split(".")[0]

    if not re.fullmatch(r"[A-Za-z0-9][A-Za-z0-9-]*", hostname):
        raise RuntimeError("Unexpected hostname format.")

    if source_dir.is_symlink() or not source_dir.is_dir():
        raise RuntimeError("Backup directory is missing or is a symlink.")

    candidates = [
        path for path in source_dir.glob("website-*.tar.gz")
        if path.is_file() and not path.is_symlink()
    ]
    if not candidates:
        raise RuntimeError("No completed backup archives found.")

    latest = max(
        candidates,
        key=lambda path: (path.stat().st_mtime_ns, path.name),
    )

    # Open the protected archive before dropping administrator privileges.
    with latest.open("rb") as original:
        os.setgroups([])
        os.setgid(account.pw_gid)
        os.setuid(account.pw_uid)
        os.umask(0o077)

        export_dir = Path(account.pw_dir) / "backup-export"
        if export_dir.is_symlink():
            raise RuntimeError("Export directory must not be a symlink.")

        export_dir.mkdir(mode=0o700, exist_ok=True)
        if not export_dir.is_dir():
            raise RuntimeError("Export path is not a directory.")
        export_dir.chmod(0o700)

        temporary = None
        try:
            with tempfile.NamedTemporaryFile(
                dir=export_dir,
                prefix=f"{hostname}-{latest.stem}-",
                suffix=".tar.gz.partial",
                delete=False,
            ) as output:
                temporary = Path(output.name)
                shutil.copyfileobj(original, output)
                output.flush()
                os.fsync(output.fileno())

            original.seek(0)
            source_hash = digest(original)
            with temporary.open("rb") as copied:
                export_hash = digest(copied)

            if source_hash != export_hash:
                raise RuntimeError("Checksum mismatch; export rejected.")

            destination = temporary.with_suffix("")
            temporary.rename(destination)
            temporary = None

            print(f"Server: {hostname}")
            print(f"Original: {latest}")
            print(f"Export: {destination}")
            print(f"ExportName: {destination.name}")
            print(f"SHA256: {export_hash}")
            print("PASS: Export copy matches the original archive.")
        finally:
            if temporary is not None:
                temporary.unlink(missing_ok=True)


if __name__ == "__main__":
    try:
        main()
    except (OSError, RuntimeError, KeyError) as error:
        raise SystemExit(f"ERROR: {error}")
