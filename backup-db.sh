#!/bin/bash
# MIET Seating Database Backup Script
# Add to crontab: 0 2 * * * /opt/miet-seating/backup-db.sh

# Configuration
DB_PATH="/opt/miet-seating/backend/miet_seating.db"
BACKUP_DIR="/backups/miet-seating"
RETENTION_DAYS=30
DATE=$(date +%F_%H-%M-%S)

# Create backup directory if it doesn't exist
mkdir -p "$BACKUP_DIR"

# Check if database exists
if [ ! -f "$DB_PATH" ]; then
    echo "ERROR: Database not found at $DB_PATH"
    exit 1
fi

# Perform backup using SQLite's .backup command
BACKUP_FILE="$BACKUP_DIR/miet_seating_$DATE.db"
sqlite3 "$DB_PATH" ".backup '$BACKUP_FILE'" 2>&1

if [ $? -eq 0 ]; then
    echo "✓ Backup successful: $BACKUP_FILE"
    
    # Compress the backup to save space
    gzip "$BACKUP_FILE"
    echo "✓ Compressed: $BACKUP_FILE.gz"
    
    # Delete backups older than retention period
    find "$BACKUP_DIR" -name "*.db.gz" -mtime +$RETENTION_DAYS -delete
    echo "✓ Cleaned up backups older than $RETENTION_DAYS days"
    
    # Show disk usage
    du -h "$BACKUP_DIR" | tail -1
else
    echo "✗ Backup failed!"
    exit 1
fi
