#!/bin/bash
set -euo pipefail

if [[ "$EUID" -ne 0 ]]; then
    echo "ERROR: Run this script with sudo." >&2
    exit 1
fi

source_dir="/var/www/html"
backup_dir="/var/backups/linux-operations-lab"

if [[ ! -f "$source_dir/index.html" ]]; then
    echo "ERROR: Website index.html is missing." >&2
    exit 1
fi

echo "PASS: Administrator access and website file verified."
# Restrict permissions on newly created backup files.
umask 077

mkdir -p "$backup_dir"
chmod 700 "$backup_dir"

# Create a unique filename marked as incomplete.
timestamp=$(date +%Y%m%d-%H%M%S)
temporary_file=$(mktemp \
    "$backup_dir/website-${timestamp}-XXXXXX.tar.gz.partial")

echo "Creating website backup..."

tar -czf "$temporary_file" -C /var/www html

# Check that the compressed archive can be read.
gzip -t "$temporary_file"
tar -tzf "$temporary_file" > /dev/null

# Publish the completed backup only after verification.
backup_file="${temporary_file%.partial}"
mv -- "$temporary_file" "$backup_file"

echo "SUCCESS: Verified archive created at $backup_file"
