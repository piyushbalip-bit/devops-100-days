#!/bin/bash

# Custom threshold from argument ($1), defaults to 80 if not provided
THRESHOLD=${1:-80}
LOGFILE="$HOME/devops/day4/health_report.log"

echo "=========================================" | tee "$LOGFILE"
echo "  System Health Report - $(date)"        | tee -a "$LOGFILE"
echo "  Host: $(hostname)"                    | tee -a "$LOGFILE"
echo "  OS: $(uname -sr)"                     | tee -a "$LOGFILE"
echo "  Threshold: ${THRESHOLD}%"             | tee -a "$LOGFILE"
echo "=========================================" | tee -a "$LOGFILE"

echo "" | tee -a "$LOGFILE"
echo "--- Uptime & Load Average ---" | tee -a "$LOGFILE"
uptime | tee -a "$LOGFILE"

echo "" | tee -a "$LOGFILE"
echo "--- Memory Usage (RAM) ---" | tee -a "$LOGFILE"
free -h | tee -a "$LOGFILE"
MEM_USAGE=$(free | awk '/^Mem:/ {printf "%.0f", $3/$2 * 100}')
if [ "$MEM_USAGE" -gt "$THRESHOLD" ]; then
    echo "WARNING: RAM usage is critical at ${MEM_USAGE}%!" | tee -a "$LOGFILE"
else
    echo "OK: RAM usage is healthy at ${MEM_USAGE}%." | tee -a "$LOGFILE"
fi

echo "" | tee -a "$LOGFILE"
echo "--- Disk Usage ---" | tee -a "$LOGFILE"
df -h / | tee -a "$LOGFILE"
DISK_USAGE=$(df / | awk 'NR==2 {print $5}' | tr -d '%')
if [ "$DISK_USAGE" -gt "$THRESHOLD" ]; then
    echo "WARNING: Disk usage is critical at ${DISK_USAGE}%!" | tee -a "$LOGFILE"
else
    echo "OK: Disk usage is healthy at ${DISK_USAGE}%." | tee -a "$LOGFILE"
fi

echo "" | tee -a "$LOGFILE"
echo "--- Top 5 Memory-Consuming Processes ---" | tee -a "$LOGFILE"
ps aux --sort=-%mem | head -n 6 | tee -a "$LOGFILE"

echo "" | tee -a "$LOGFILE"
echo "Report saved to: $LOGFILE"
