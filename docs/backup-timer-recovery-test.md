# Backup timer recovery test

## Objective
Verify that Ansible restores a disabled and stopped backup timer.

## Procedure and observed results
1. Ran sudo systemctl disable --now website-backup.timer.
2. Confirmed the timer was disabled and inactive.
3. Ran ansible/backup.yml.
   - The timer management task reported changed.
   - Recap: ok=6, changed=1, unreachable=0, failed=0.
4. Confirmed the timer was enabled, active, and scheduled.
5. Ran the same playbook again.
   - Recap: ok=6, changed=0, unreachable=0, failed=0.

## Conclusion
Ansible corrected the timer configuration drift.
The repeat run required no further changes.

## Scope
This test verifies timer configuration recovery.
It does not verify a new backup execution or restore.
Recovery requires running the playbook.
