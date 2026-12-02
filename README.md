# Linux Operations Lab

A hands-on Linux administration project using Red Hat Enterprise Linux,
Apache, Bash, and systemd in a VirtualBox VM.

## Completed
- Installed and registered a RHEL VM named web01.
- Configured SSH access through localhost port forwarding.
- Deployed an Apache webpage with SELinux enforcing.
- Allowed HTTP through firewalld.
- Tested an Apache outage and service recovery.
- Created a backup script with restricted permissions and archive checks.
- Extracted a backup and verified its contents against the original.
- Installed a systemd backup service and daily 18:00 timer.
- Verified a backup triggered by a temporary test timer.

## Project files
- scripts/backup-website.sh: website backup script
- systemd/website-backup.service: runs the script as root
- systemd/website-backup.timer: daily schedule with missed-run catch-up
- website/index.html: lab webpage
- docs/: project notes and evidence

## Current limitations
Backups contain the website files, not the entire server configuration.
Backups are stored inside the same VM.
Ansible automation has not yet been implemented.
