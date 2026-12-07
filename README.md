# Linux Operations Lab

A two-VM Linux administration and automation lab using RHEL, Apache,
Ansible, Bash, systemd, firewalld, and Git.

The project began with manual server configuration, then progressed to
Ansible configuration management and deployment to a second Linux VM.

## Architecture

| Machine | Role | Private IP |
|---|---|---|
| web01 | Ansible control node and locally managed web server | 192.168.50.11 |
| web02 | Remote server managed over SSH | 192.168.50.12 |

Both VMs run RHEL 10.3 in VirtualBox, with 2 CPUs and 2 GB RAM each.
Each has a NAT adapter for internet access and an internal-network
adapter for communication between the VMs.

VirtualBox internal network: linux-operations-lab

Windows localhost port forwarding:

| VM | SSH port | HTTP port |
|---|---|---|
| web01 | 2222 | 8080 |
| web02 | 2223 | 8081 |

These forwards bind to 127.0.0.1 on Windows. They do not publish the
websites to the internet.

## What Ansible manages

- Apache installation, startup, and running state.
- A webpage rendered from a Jinja2 template using the target hostname.
- Webpage ownership, permissions, and SELinux file type.
- firewalld installation and running state.
- HTTP access in the public zone, both runtime and permanent.
- Backup directory ownership and permissions.
- Installation of the Bash backup script and systemd units.
- A daily backup timer scheduled for 18:00 in the target VM's timezone.

SELinux remains enforcing. The public zone was verified to contain
both network adapters on web02. Verify zone assignments when adapting
the lab. The playbook does not assign interfaces to firewall zones.

## Prerequisites

Before running the playbooks:

- Install RHEL and configure the machine's hostname and networking.
- Register the system and enable BaseOS and AppStream repositories.
- Create a user with sudo access.
- For remote management, enable SSH and install the control node's
  public key in the managed user's authorized_keys.
- Verify the managed server's SSH host fingerprint.
- Install Ansible Core on the control node.

Tested with Ansible Core 2.16.19 and ansible.posix 2.1.0.

The supplied remote inventory uses the lab's IP address, username,
Python path, and private-key path. Adjust them for another environment.
Private keys and passwords must not be committed to Git.

## Run the automation

Run commands from the project root on web01.

Install the collection dependency:


```bash
ansible-galaxy collection install -r ansible/requirements.yml
```

For a new terminal session, if the Ansible key is not already loaded
in an accessible SSH agent:

```bash
eval "$(ssh-agent -s)"
ssh-add ~/.ssh/id_ed25519_ansible
```

Enter the key's passphrase when prompted.

### Manage web01 locally

```bash
ansible-playbook -i ansible/inventory.ini ansible/site.yml --syntax-check
ansible-playbook -i ansible/inventory.ini ansible/site.yml --ask-become-pass
```

Enter web01's Linux sudo password at the BECOME prompt.

### Manage web02 remotely

```bash
ansible -i ansible/inventory-remote.ini webservers -m ansible.builtin.ping
ansible-playbook -i ansible/inventory-remote.ini ansible/site.yml --syntax-check
ansible-playbook -i ansible/inventory-remote.ini ansible/site.yml --ask-become-pass
```

Enter web02's Linux sudo password at the BECOME prompt.
This password is separate from the SSH key's passphrase.

Repeat a successful playbook run to check idempotence. When the managed
configuration already matches, expect changed=0 and failed=0.

## Project files

| File | Purpose |
|---|---|
| ansible/inventory.ini | Local web01 inventory |
| ansible/inventory-remote.ini | Remote web02 inventory |
| ansible/requirements.yml | Collection dependency and version |
| ansible/inspect.yml | Displays server facts |
| ansible/webserver.yml | Manages Apache, webpage, and HTTP firewall rule |
| ansible/backup.yml | Manages backup script, directory, service, and timer |
| ansible/site.yml | Runs webserver and backup playbooks in order |
| ansible/templates/index.html.j2 | Current webpage deployment source |
| website/index.html | Original static page retained from the manual phase |
| scripts/backup-website.sh | Website backup script |
| systemd/website-backup.service | Runs the backup script as root |
| systemd/website-backup.timer | Daily schedule with missed-run catch-up |
| docs/ | Test records and project documentation |

## Backup behavior

The script archives /var/www/html into
/var/backups/linux-operations-lab.

It checks administrator access and the source page, creates a uniquely
named partial archive, verifies gzip and tar readability, then renames
the completed archive. New archives have restricted permissions.

The timer uses Persistent=true to catch up after a missed calendar run
when it becomes active again. It cannot execute while the VM is off.

Archive readability checks do not replace a restore test.

## Validation completed

- Local and remote Ansible module execution.
- Remote sudo access to web02.
- Apache recovery after an intentional service stop on web01.
- Backup timer recovery after disabling it on web01.
- Repeat playbook runs with changed=0.
- Deployment to a separately installed and prepared web02 VM.
- Host-specific webpage rendering, including "web02 is online".
- HTTP access from Windows to web02 on localhost port 8081.
- Ansible HTTP-rule correction followed by HTTP 200 from web01 to web02.
- Successful backup execution and isolated extraction on web02.
- Restored web02 page matched the live page using cmp.
- Manual SCP export of a web01 backup to Windows D:.
- Matching Linux and Windows SHA-256 archive checksums.
- Successful extraction of the Windows copy with expected page content.

See docs/ for detailed test records. Earlier task counts describe the
playbook versions tested at that time.

## Limitations

- VM creation, OS installation, registration, users, SSH access, private
  networking, and VirtualBox forwarding remain separate setup steps.
- The playbooks do not provision an entire VM from scratch.
- Recovery requires running Ansible; there is no continuous monitoring.
- The playbook's HTTP check runs on the managed server's loopback address.
  External access was verified separately.
- Backups contain website files, not the entire server configuration.
- Daily backup creation is automated; copying archives to Windows is manual.
- The Windows copy is outside the VM but on the same physical laptop.
- Backup retention keeps the five newest completed archives on each VM. Off-site storage is not yet implemented.


## Daily operations and health checks

See the [operating guide](docs/operations-guide.md) for startup,
health checks, repairs, backup investigation, and shutdown.

The health-check playbook checks Apache, the backup timer, local
HTTP response and hostname, SELinux, backup existence, and freshness.
The default maximum backup age is 48 hours.

Run from the project root on web01:

    ansible-playbook -i ansible/inventory.ini ansible/healthcheck.yml --ask-become-pass

For web02:

    ansible-playbook -i ansible/inventory-remote.ini ansible/healthcheck.yml --ask-become-pass

Override the age limit for one run with -e backup_max_age_hours=72.

These checks run manually and do not repair configuration.
The HTTP check runs inside each target VM; access from another
machine must be checked separately.

Validation records:
- [Apache outage detection and recovery](docs/healthcheck-recovery-test.md)
- [Backup freshness threshold](docs/backup-freshness-test.md)
- [Backup failure sequencing](docs/backup-failure-sequencing-test.md)
- [Retained-backup restoration](docs/retained-backup-restore-test.md)

## Version 1 completion

Version 1 passed final acceptance checks on December 6, 2026.
See the [project summary](docs/project-summary-v1.md).

### Combined Windows backup transfer

Keep Get-LabBackup.ps1 and Export-AndGet-LabBackup.ps1 together in
D:\LinuxLab\Scripts. Both scripts are versioned in scripts/.

Run in Windows PowerShell:

    & 'D:\LinuxLab\Scripts\Export-AndGet-LabBackup.ps1' -Server web01
    & 'D:\LinuxLab\Scripts\Export-AndGet-LabBackup.ps1' -Server web02

The wrapper prepares a Linux export, reads its filename and checksum,
then downloads and verifies it. Commands are manually initiated and
may prompt for Linux login and sudo passwords.

It exports the newest existing backup, not a newly created backup.
The transfer workflow does not enforce backup freshness.
Linux export copies and Windows copies have no automatic retention.
