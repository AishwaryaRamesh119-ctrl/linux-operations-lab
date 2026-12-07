# Retained backup restore test

Test date: December 6, 2026
Host: web01

## Purpose
Verify that a backup retained after enabling retention can be
extracted and its webpage recovered.

## Archive tested
website-20261206-204821-ZG1nnq.tar.gz

## Procedure
1. Listed the backup directory and observed five completed archives.
2. Selected the newest archive.
3. Extracted it into /var/tmp/retention-restore.u7rzxD.
4. Compared the extracted html/index.html with
   /var/www/html/index.html using cmp.

## Result
Extraction succeeded, and cmp reported identical file contents:
PASS: Retained backup restores an identical webpage.

The live website and original archive were not modified.

## Scope
This verifies extraction and webpage content for one retained archive.
It does not demonstrate full-server recovery, restoration of file
security metadata, or successful restoration of every retained archive.
