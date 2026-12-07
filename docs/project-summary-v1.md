# Linux Operations Lab: version 1

## Status
Core implementation and final acceptance checks completed.
Acceptance date: December 6, 2026.
Implementation revision tested: 8a7737f.

## Project overview
Built a two-server RHEL lab in VirtualBox, beginning with manual
Linux administration and progressing to reusable Ansible automation.
web01 acts as both a locally managed web server and the Ansible
control node. It manages web02 over SSH on a private network.

## Delivered capabilities
- Apache deployment with hostname-specific Jinja2 webpages.
- HTTP firewall configuration while SELinux remains enforcing.
- Scheduled website backups using Bash and systemd.
- Retention of the five newest completed archives on each VM.
- Manual health checks, including a 48-hour backup freshness limit.
- HTTP access checks from web01 to web02.
- Scripted Linux export and verified Windows download using SHA-256.
- Git version control, an operating guide, and test records.

## Validation evidence
- Repeated configuration runs demonstrated idempotence.
- An intentional Apache outage was detected and repaired.
- Network HTTP failure was detected and firewall access repaired.
- Retained archive extraction recovered identical webpage content.
- An isolated systemd test skipped the post-step after failure.
- A temporary zero-hour freshness limit correctly triggered failure.
- Windows downloads matched verified Linux export checksums.
- An incorrect checksum prevented publication and cleaned up the
  temporary download file.
- The combined export/download workflow passed for both VMs.

## Final acceptance results
web01 health:
ok=11, changed=0, unreachable=0, failed=0.
Five completed archives; newest age 1.28 hours.

web02 health:
ok=11, changed=0, unreachable=0, failed=0.
Three completed archives; newest age 0.95 hours.

HTTP from web01 to web02:
ok=3, changed=0, unreachable=0, failed=0.

Git was synced and clean at implementation revision 8a7737f.

## Limitations
Initial VM creation, OS installation, registration, and network/SSH
preparation remain manual.
Backups cover website files, not full-server recovery.
Health checks and repairs are manually initiated.
Transfers may require passwords and are not scheduled.
The export workflow selects an existing archive without an age check.
Export and Windows-copy retention are not configured.
Windows copies are outside the VMs but on the same physical laptop.
Continuous monitoring, off-site storage, and unattended transfers
are future enhancements, not requirements for version 1.

## Portfolio summary
Built and validated a two-node RHEL operations lab using Ansible,
Apache, firewalld, SELinux, Bash, Python, systemd, and PowerShell.
Automated server configuration and scheduled backup retention,
implemented health and network-access checks, demonstrated recovery
from controlled failures, and verified Linux-to-Windows backup
transfers using SHA-256 checksums.
