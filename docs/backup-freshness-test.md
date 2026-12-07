# Backup freshness check

Test date: December 6, 2026

## Configuration
The health-check playbook checks that the newest completed archive's
modification time is between 0 and 48 hours old.

The limit can be overridden for one run:
-e backup_max_age_hours=72

Future-dated archives fail the check.

## Observed results
- web01, default 48-hour limit:
  ok=11, changed=0, unreachable=0, failed=0.
- web02, default 48-hour limit:
  ok=11, changed=0, unreachable=0, failed=0.
- web01, temporary zero-hour limit:
  The freshness assertion rejected a backup aged 0.56 hours.
  Recap: ok=10, changed=0, unreachable=0, failed=1.

## Scope
The failure test changed only the limit for that invocation.
The saved default remained 48 hours.
No backup files or service settings were modified by these checks.

Freshness is based on file modification time, not archive contents.
This does not replace a restore test or provide continuous monitoring.
The future-timestamp failure case was not separately tested.
