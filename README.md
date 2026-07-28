# Automated Backup Tool 🚀

A Bash script designed to automate system backups by compressing directories into timestamped .tar.gz archives, cleaning up backups older than 7 days, and syncing them to a remote server.

## Features
- Dynamic argument validation & automated directory creation.
- Clean path archiving using tar -C.
- Retention policy: Auto-deletes backups older than 7 days (find -mtime +7).
- remote transfer via rsync.

## Usage
./backup.sh <source_dir> <backup_dir> [remote_destination]