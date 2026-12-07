# Combined Linux export and Windows download test

## Purpose
Export-AndGet-LabBackup.ps1 combines the Linux export and Windows
download steps into one manually initiated command per server.

## Workflow
1. Connect to the selected VM over SSH.
2. Run /usr/local/sbin/export-backup with sudo.
3. Check the SSH exit code.
4. Read and validate the reported server, export filename,
   SHA-256 checksum, and export verification message.
5. Call Get-LabBackup.ps1 to download and verify the archive.

## Observed results
Both server runs reported:
PASS: Download verified and saved.

web02:
web02-website-20261206-210844-yRDZeS.tar-3nudju16.tar.gz

web01:
web01-website-20261206-204821-ZG1nnq.tar-ja0_6l91.tar.gz

Files were saved in the corresponding server folders under
D:\LinuxLab\Backups.

No manual copying of filenames or checksums was needed.

## Usage
Run in Windows PowerShell:

    & 'D:\LinuxLab\Scripts\Export-AndGet-LabBackup.ps1' -Server web01
    & 'D:\LinuxLab\Scripts\Export-AndGet-LabBackup.ps1' -Server web02

Keep Get-LabBackup.ps1 in the same directory as the wrapper.

## Limitations
- Commands are started manually.
- SSH, sudo, and SCP may prompt for passwords.
- The newest existing archive is exported; no fresh backup is created.
- Backup age is not checked by the transfer workflow.
- Export and Windows-copy retention are not configured.
- No unattended schedule is configured.
- Copies remain on the same physical laptop.
- Wrapper metadata-rejection paths were not separately tested.
