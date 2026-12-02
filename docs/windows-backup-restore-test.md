# Windows backup transfer and restore test

## Test date
December 2, 2026

## Procedure
1. Created a fresh website backup using website-backup.service.
2. Copied the archive into a restricted export directory for aramesh.
3. Transferred it to Windows using SCP over SSH.
4. Compared SHA-256 checksums on Linux and Windows.
5. Extracted the Windows copy into a separate restore-test directory.
6. Read the restored html/index.html.

## Results
- Linux and Windows archive checksums matched:
  e56b9acac8813fd21a1714f8fbe181aca66ac3aba0aae51105389e17bf95f350
- Archive extraction completed successfully.
- The restored HTML contained the expected updated paragraph:
  Website deployment is managed with Ansible.
- The live website was not modified by this test.

## Backup location
D:\LinuxLab\Backups\website-20261202-154228.tar.gz

## Limitations
The Windows transfer is manual.
The exported copy is outside the VM but on the same physical laptop.
This test verifies website content extraction, not full server recovery.
