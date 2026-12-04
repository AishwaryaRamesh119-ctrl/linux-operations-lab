# Backup retention verification

Test date: December 4, 2026

## Configuration
- Retain the five newest completed website archives by modification time.
- Exclude symlinks and incomplete .partial files.
- Default to preview mode; deletion requires --apply.
- Ansible installs the retention script.
- The systemd service runs retention through ExecStartPost only after
  the backup script exits successfully.

## Observed results
### web01
- Preview listed KEEP and WOULD REMOVE entries without deleting files.
- At 16:41:40, the service created a new backup successfully.
- Retention removed five older archives and kept the five newest.
- The service completed successfully.

### web02
- Ansible deployment: ok=8, changed=2, unreachable=0, failed=0.
- At 16:48:01, the service created a new backup successfully.
- Retention kept both existing archives because there were fewer than five.
- The service completed successfully.

## Scope and limitations
- Retention is based on archive count, not days.
- Multiple runs in one day can replace older recovery points.
- Archive checks verify readability; restore tests remain separate.
- Backups contain website files, not the whole server.
- Backups on each VM remain on the same physical laptop.
- The backup-failure path was not deliberately tested in this verification.
