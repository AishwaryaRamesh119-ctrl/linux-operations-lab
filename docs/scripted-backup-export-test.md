# Scripted backup export and Windows download

## Implementation
scripts/export-backup.py selects the newest completed website archive
by modification time from /var/backups/linux-operations-lab.

It opens the protected source archive, then drops privileges to
aramesh before creating the export.

Exports are uniquely named, have restricted permissions, and are
published after their SHA-256 checksum matches the source.

Ansible installs the script as /usr/local/sbin/export-backup,
owned by root with mode 0750.

## Observed verification
- Python syntax check passed.
- web01 Ansible deployment:
  ok=8, changed=1, unreachable=0, failed=0.
- The installed script ran successfully on web01 and web02.
- Both reported that their export matched the original archive.

## Windows integration test
The PowerShell download script downloaded this web02 export:
web02-website-20261206-210844-yRDZeS.tar-7naitwxj.tar.gz

Expected and verified SHA-256:
496a462bd0df7c37cf08142c1fb274db2a9c06a26bad176a96fb0a3acc27befe

Result:
PASS: Download verified and saved.

## Scope
Export and download commands were initiated manually.
The export script copies an existing backup; it does not create a
fresh website backup or check its age.
The export filename and checksum were passed to PowerShell manually.
Previous exports are not automatically removed.
The script currently assumes the export user is aramesh.
No unattended transfer schedule has been configured.
Windows copies remain on the same physical laptop.
