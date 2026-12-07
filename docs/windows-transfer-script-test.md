# Windows backup download script

## Purpose
scripts/Get-LabBackup.ps1 downloads a prepared Linux backup export
to D:\LinuxLab\Backups\web01 or D:\LinuxLab\Backups\web02.

Parameters:
- Server: web01 or web02
- ExportName: filename in /home/aramesh/backup-export
- ExpectedHash: verified SHA-256 checksum of that export

## Behavior
- Uses SSH port 2222 for web01 and 2223 for web02.
- Downloads to a uniquely named temporary .partial file.
- Checks the SCP exit code and downloaded file's SHA-256 checksum.
- Publishes the final filename only after verification.
- Recognizes an existing file with a matching checksum.
- Refuses to replace an existing file with a different checksum.
- Cleans up its temporary download file on failure.

## Verification
Manual downloads from both VMs matched their verified Linux exports.

The script's web02 download path was exercised after preserving
the previous Windows copy under another name. It reported:
PASS: Download verified and saved:
D:\LinuxLab\Backups\web02\web02-20261206-210844.tar.gz

Existing-file checks were reported successful by the operator.
Checksum-mismatch and interrupted-transfer paths were not tested.

## Scope
Preparing exports on Linux remains manual.
The script requires an explicit export filename and expected checksum.
It does not automatically select or create the latest backup.
Authentication may prompt for the Linux login password.
No scheduled Windows task has been configured.
Windows copies remain on the same physical laptop as the VMs.

## PowerShell execution
During testing, Process-scoped RemoteSigned was used to permit the
locally created script. This setting expires when the session closes
and does not override organization-enforced Group Policy.
