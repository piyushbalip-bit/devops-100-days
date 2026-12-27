#!/bin/bash

THRESHOLD=${1:-80}
LOGDIR="$HOME/devops/day5"
LOGFILE="$LOGDIR/health_report.log"
MAX_SIZE=5120   # 5 KB cap (small for testing; in prod use 5242880 for 5 MB)

# Log rotation: if log exceeds MAX_SIZE, compress & archive it
if [ -f "$LOGFILE" ]; then
    FILE_SIZE=$(stat -c%s "$LOGFILE")
    if [ "$FILE_SIZE" -gt "$MAX_SIZE" ]; then
        TIMESTAMP=$(date +%Y%m%d_%H%M%S)
        gzip -c "$LOGFILE" > "$LOGDIR/health_report_${TIMESTAMP}.log.gz"
        > "$LOGFILE"
        echo "[ROTATED] Old log archived to health_report_${TIMESTAMP}.log.gz" >> "$LOGFILE"
    fi
fi

# Append new report (instead of overwriting)
{
    echo "========================================="
    echo "  System Health Report - $(date)"
    echo "  Host: $(hostname) | OS: $(uname -sr)"
    echo "  Threshold: ${THRESHOLD}%"
    echo "========================================="
    uptime
    free -h
    MEM_USAGE=$(free | awk '/^Mem:/ {printf "%.0f", $3/$2 * 100}')
    [ "$MEM_USAGE" -gt "$THRESHOLD" ] && echo "WARNING: RAM at ${MEM_USAGE}%!" || echo "OK: RAM at ${MEM_USAGE}%."

    df -h /
    DISK_USAGE=$(df / | awk 'NR==2 {print $5}' | tr -d '%')
    [ "$DISK_USAGE" -gt "$THRESHOLD" ] && echo "WARNING: Disk at ${DISK_USAGE}%!" || echo "OK: Disk at ${DISK_USAGE}%."

    echo "--- Top 5 Memory Processes ---"
    ps aux --sort=-%mem | head -n 6
    echo ""
} >> "$LOGFILE"
