#!/bin/bash
 
# =====================================================
# Automated Backup Tool
# Author: Ziad Elmelegy
# Description: Compresses a source folder into a dated archive, deletes backups older than 7 days, and optionally syncs the archive to a remote/second location.
# Usage: ./backup.sh <source_dir> <backup_dir> [remote_destination]
# =====================================================
 
# ---- 1. Validate arguments ----
if [ -z "$1" ] || [ -z "$2" ]; then
    echo "Usage: $0 <source_dir> <backup_dir> [remote_destination]"
    exit 1
fi

SOURCE_DIR="$1"
BACKUP_DIR="$2"
REMOTE_DEST="$3"

if [ ! -d "$SOURCE_DIR" ]; then
    echo "Error: source directory '$SOURCE_DIR' does not exist."
    exit 1
fi

# Create the backup directory if it doesn't exist yet
mkdir -p "$BACKUP_DIR"

# ---- 2. Build the archive name with today's date ----
DATE=$(date +%Y-%m-%d_%H-%M-%S)
SOURCE_NAME=$(basename "$SOURCE_DIR")
ARCHIVE_NAME="${SOURCE_NAME}_backup_${DATE}.tar.gz"
ARCHIVE_PATH="$BACKUP_DIR/$ARCHIVE_NAME"

echo "==============================================="
echo " Automated Backup"
echo " Source: $SOURCE_DIR"
echo " Destination: $ARCHIVE_PATH"
echo "==============================================="
echo ""

# ---- 3. Compress the source folder ----
tar -czf "$ARCHIVE_PATH" -C $(dirname "$SOURCE_DIR") "$SOURCE_NAME"
if [ $? -eq 0 ]; then
    echo "Backup created: $ARCHIVE_PATH"
    echo "Size: $(du -h "$ARCHIVE_PATH" | cut -f1)"
else
    echo "Error: tar command failed."
    exit 1
fi
echo ""

# ---- 4. Delete backups older than 7 days ----
echo "------ Cleaning up backups older tahn 7 days -----"
OLD_BACKUPS=$(find "$BACKUP_DIR" -name "*_backup_*.tar.gz" -mtime +7)
if [ -z "$OLD_BACKUPS" ]; then 
    echo "No old backups to delete."
else    
    echo "Deleting:"
    echo "$OLD_BACKUPS"
    find "$BACKUP_DIR" -name "*_backup_*.tar.gz" -mtime +7 -delete
fi
echo ""

# ---- 5. sync to a remote/second destination ----
if [ -n "$REMOTE_DEST" ]; then  
    echo "----- Syncing to remote destination -----"
    rsync -avz "$ARCHIVE_PATH" "$REMOTE_DEST"
    if [ $? -eq 0 ]; then
        echo "Synced successfully to $REMOTE_DEST"
    else
        echo "Warning: rsync failed Backup still exists locally at $ARCHIVE_PATH"
    fi
else
    echo "No remkote destination given - backup kept locally only."
fi

echo ""
echo "======================================"
echo " Backup complete"
echo "======================================"