# Windows download checksum rejection test

## Purpose
Verify that an incorrect expected checksum prevents publication
of a downloaded backup and triggers temporary-file cleanup.

## Script change
Added the optional DestinationRoot parameter.
Its default remains D:\LinuxLab\Backups.

## Method
- Used a separate, uniquely named transfer-test directory.
- Downloaded web02-20261206-210844.tar.gz from web02.
- Supplied 64 zeroes as the deliberately incorrect expected SHA-256.
- Confirmed the specific checksum-mismatch exception.
- Checked that the final archive did not exist.
- Checked that no .partial files remained.

## Observed results
PASS: Incorrect checksum was rejected.
PASS: No final archive was published.
PASS: Temporary download file was cleaned up.

## Scope
Existing verified backups were outside the test directory.
This tested rejection of a wrong expected checksum after a completed
transfer. It did not simulate an interrupted network transfer or
modify the source archive.
