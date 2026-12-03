#!/bin/bash
# analyse-logs.sh: summarise the CloudByte app log into a timestamped report.
# Author:  Nazeri
# Created: 02.12.2026
# Purpose: Count entries by severity, find the busiest hour, list CRITICAL
#          entries; save to /logs/reports/ and print to the screen.
# Usage:   sudo bash analyse-logs.sh

set -eo pipefail

# --- Sudo guard -----------------------------------------------------------
if [ "$EUID" -ne 0 ]; then
    echo "Error: analyse-logs.sh must be run as root (it writes to /logs/reports)."
    echo "Hint: sudo bash $0"
    exit 1
fi

# --- Config ---------------------------------------------------------------
LOG=/logs/cloudbyte-app.log
REPORT="/logs/reports/log-analysis-$(date +%F_%H-%M-%S).txt"

if [ ! -s "$LOG" ]; then
    echo "Error: $LOG is missing or empty. Run log-generator.sh first."
    exit 1
fi

# --- Report: printed and saved in one pass --------------------------------
{
    echo "=== Log analysis of $LOG ($(wc -l < "$LOG") entries) ==="
    echo ""
    echo "--- Entries by severity ---"
    awk '{ print $3 }' "$LOG" | sort | uniq -c | sort -rn
    echo ""
    echo "--- Busiest hour (count, hour) ---"
    awk '{ print $2 }' "$LOG" | cut -c1-2 | sort | uniq -c | sort -rn | awk 'NR==1'
    echo ""
    echo "--- CRITICAL entries ---"
    grep '\[CRITICAL\]' "$LOG" || echo "(none)"
} | tee "$REPORT"

echo ""
echo "Report saved to $REPORT"
