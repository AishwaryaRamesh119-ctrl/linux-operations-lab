# Backup failure sequencing test

Test date: December 6, 2026
Host: web01

## Purpose
Verify that systemd skips ExecStartPost when a Type=oneshot
service's main command fails.

## Method
Created an isolated transient service with:
- Type=oneshot
- ExecStart=/usr/bin/false
- ExecStartPost configured to create a marker in a temporary directory

The real backup and retention scripts were not invoked.

## Observed results
- The main process exited with status 1.
- systemd reported result 'exit-code'.
- The follow-up marker was absent.
- The marker check printed:
  PASS: The follow-up command was skipped after failure.

## Conclusion and scope
The test verified systemd's failure sequencing.
The installed website-backup.service uses Type=oneshot and
ExecStartPost for retention, so this ordering is relevant to it.

This was not an end-to-end failure test of the real backup script.
It did not simulate disk exhaustion, archive corruption, or
retention failure. The live website and real backups were untouched.
