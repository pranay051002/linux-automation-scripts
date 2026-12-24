#!/bin/bash

# Backup Configuration
SOURCE_DIR="${SOURCE_DIR:-$HOME/data}"
BACKUP_DIR="${BACKUP_DIR:-$HOME/backups}"
S3_BUCKET="${S3_BUCKET:-s3://your-backup-bucket}"

# Date and Backup File
DATE=$(date +"%Y-%m-%d_%H-%M-%S")
BACKUP_FILE="backup_$DATE.tar.gz"

# Log File Configuration
LOG_FILE="${LOG_FILE:-$HOME/backup.log}"

touch "$LOG_FILE"
exec > >(tee -a "$LOG_FILE") 2>&1

echo "=================================="
echo "Automated Backup Report"
echo "Date: $(date)"
echo "Source: $SOURCE_DIR"
echo "Destination: $S3_BUCKET"
echo ""

# Check Source Directory
if [ ! -d "$SOURCE_DIR" ]; then
    echo "STATUS: FAILURE"
    echo "ERROR: Source directory does not exist!"
    echo ""
    exit 1
fi

# Create Backup Directory
mkdir -p "$BACKUP_DIR"

# Compress Source Directory
tar -czf "$BACKUP_DIR/$BACKUP_FILE" \
    -C "$SOURCE_DIR" .

# Check Compression Status
if [ $? -ne 0 ]; then
    echo "STATUS: FAILURE"
    echo "ERROR: Backup compression failed!"
    echo ""
    exit 1
fi

echo "Compression: SUCCESS"
echo "Backup File: $BACKUP_FILE"
echo ""

# Upload Backup to AWS S3
aws s3 cp "$BACKUP_DIR/$BACKUP_FILE" \
    "$S3_BUCKET/$BACKUP_FILE"

# Check Upload Status
if [ $? -eq 0 ]; then
    echo "Upload: SUCCESS"
    echo "STATUS: SUCCESS"
    echo "Backup completed successfully!"

    # Remove local backup after successful upload
    rm -f "$BACKUP_DIR/$BACKUP_FILE"
else
    echo "Upload: FAILED"
    echo "STATUS: FAILURE"
    echo "ALERT: Backup upload failed!"
    echo "Local backup retained for recovery."
    echo ""
    exit 1
fi

echo ""
echo "=================================="
echo ""
