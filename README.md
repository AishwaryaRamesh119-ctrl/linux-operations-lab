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
Scheduled backups are stored inside the VM. A manual copy was transferred
to Windows, verified with matching SHA-256 checksums, and successfully
extracted. Both copies remain on the same physical laptop.
Ansible manages Apache, webpage deployment, and scheduled backup configuration.

## Ansible automation

Run these commands from the project root on web01:

```bash
ansible-playbook -i ansible/inventory.ini ansible/site.yml --syntax-check
ansible-playbook -i ansible/inventory.ini ansible/site.yml --ask-become-pass
```

The inventory uses a local connection: Ansible runs on web01 and manages
that same VM. Enter the Linux sudo password at the BECOME prompt.

### Playbooks
- ansible/inspect.yml: gathers and displays server information.
- ansible/webserver.yml: installs Apache, deploys the webpage, enables
  and starts Apache, and checks for HTTP 200.
- ansible/backup.yml: installs the backup script and systemd units,
  manages backup directory permissions, and enables the daily timer.
- ansible/site.yml: runs the webserver and backup playbooks in order.

### Prerequisites and scope
- Tested on an existing RHEL 10.3 VM with Ansible Core 2.16.19.
- Requires enabled package repositories and a user with sudo access.
- VM creation, RHEL registration, SSH access, firewall configuration,
  and Windows-to-VM port forwarding were configured separately.
- The backup schedule uses the VM's local timezone.
- Fresh-VM provisioning and remote Ansible management are not yet tested.

### Validation completed
- Stopped Apache intentionally and confirmed HTTP connection failure.
- Ran the webserver playbook: Apache recovered and HTTP 200 passed.
- Repeated the playbook: changed=0.
- Deployed an updated webpage and confirmed it in the browser.
- Ran the backup playbook twice: changed=0 and failed=0 on both runs.
- Confirmed the daily backup timer remains scheduled.
- Ran the combined playbook: ok=11, changed=0, unreachable=0, failed=0.
