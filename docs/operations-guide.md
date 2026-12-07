# Linux Operations Lab: operating guide

## Start the lab
Start web01 and web02 in VirtualBox.
Connect to web01 through PuTTY:
- Host: 127.0.0.1
- Port: 2222
- Username: aramesh

On web01, enter the project directory:

    cd ~/linux-operations-lab
    git status

Check loaded SSH keys:

    ssh-add -l

If no SSH agent is available:

    eval "$(ssh-agent -s)"

If the Ansible key is not loaded:

    ssh-add ~/.ssh/id_ed25519_ansible

## Check server health
Run these from the project directory on web01.

Check web01:

    ansible-playbook -i ansible/inventory.ini ansible/healthcheck.yml --ask-become-pass

Check web02:

    ansible-playbook -i ansible/inventory-remote.ini ansible/healthcheck.yml --ask-become-pass

Enter the target server's Linux sudo password at the BECOME prompt.

Checks cover Apache, the backup timer, HTTP response and hostname,
SELinux, backup existence, and a default maximum backup age of 48 hours.

Override the age limit for one run by adding:

    -e backup_max_age_hours=72

Checks report failures without repairing them.
A failed task stops later checks for that host.
The HTTP check runs inside the target VM, not from another machine.

## Repair managed configuration
These commands can change server configuration.

Configure web01:

    ansible-playbook -i ansible/inventory.ini ansible/site.yml --ask-become-pass

Configure web02:

    ansible-playbook -i ansible/inventory-remote.ini ansible/site.yml --ask-become-pass

For Apache-only configuration, use ansible/webserver.yml instead.
Rerun the health check after repair.

## Investigate backups
Run these on the server being investigated:

    hostname
    systemctl list-timers --all website-backup.timer --no-pager
    sudo journalctl -u website-backup.service -n 30 --no-pager
    sudo ls -lht /var/backups/linux-operations-lab

To connect to web02 from web01:

    ssh -i ~/.ssh/id_ed25519_ansible aramesh@192.168.50.12

To deliberately create a fresh backup:

    sudo systemctl start website-backup.service

After a successful backup, retention permanently removes archives
beyond the five newest completed backups. This is five backups,
not five days.

To preview retention without deleting anything:

    sudo python3 /usr/local/sbin/retain-backups

A successfully completed oneshot backup service may show inactive.
Use exit to leave the nested web02 SSH session.

## Verify recovery
Extract a selected archive into a new temporary directory.
Do not extract over the live website.
Compare its html/index.html with the live file using cmp.

See retained-backup-restore-test.md and windows-backup-restore-test.md.
An older backup may legitimately differ from the current website.

## View the websites from Windows
- web01: http://127.0.0.1:8080
- web02: http://127.0.0.1:8081

## Troubleshooting
- No route to host: check VM power and private networking.
- SSH permission denied: check the loaded SSH key.
- Incorrect sudo password: use the target server's Linux password.
- Apache inactive: inspect the service and apply configuration.
- Backup too old: inspect the timer and backup journal.
- VM downtime may explain an old backup.

## Save and shut down
On web01, review changes with git status and git diff.
Commit and push intended project files.
Never commit passwords, private keys, or backup archives.

Shut down web02 first, then web01.
Run inside each VM:

    sudo shutdown -h now

Wait for VirtualBox to show Powered Off.

## Limitations
Initial VM, OS, registration, networking, and SSH setup are separate.
Backups contain website files, not the whole server.
The Windows backup copy is manual and on the same physical laptop.
Continuous monitoring and automatic repair are not configured.

## Combined Windows backup transfer

Keep both VMs running. Use Windows PowerShell, not a Linux SSH prompt.
Keep Get-LabBackup.ps1 and Export-AndGet-LabBackup.ps1 together in
D:\LinuxLab\Scripts.

Run:

    & 'D:\LinuxLab\Scripts\Export-AndGet-LabBackup.ps1' -Server web01
    & 'D:\LinuxLab\Scripts\Export-AndGet-LabBackup.ps1' -Server web02

Enter the selected VM's Linux passwords when prompted.
Expect: PASS: Download verified and saved.

If locally created scripts are blocked, the session-only setting
used in this lab was:

    Set-ExecutionPolicy -Scope Process -ExecutionPolicy RemoteSigned

This expires when the PowerShell window closes.
Do not override organization-enforced policies.

Files are saved under D:\LinuxLab\Backups\web01 or web02.
The workflow verifies transfer integrity using SHA-256.
It does not create a fresh backup, enforce archive age, or schedule
transfers. Check server health separately before exporting.
Export copies and Windows copies are not automatically pruned.
