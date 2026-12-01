#!/bin/bash
# disk-usage-tracker.sh: CloudByte per-team disk usage logger
# Author: Nazeri
# Created: 2026-11-30
# Purpose: Append one CSV row of per-team byte totals to
#          /shared/company-docs/disk-usage.csv
# Usage: sudo bash scripts/disk-usage-tracker.sh

set -eo pipefail

if [ "$EUID" -ne 0 ]; then
    echo "Error: run with sudo." >&2
    echo "Hint: sudo bash $0" >&2
    exit 1
fi

CSV=/shared/company-docs/disk-usage.csv

if [ ! -f "$CSV" ]; then
    echo "timestamp,engineering,marketing,operations,total" > "$CSV"
fi

eng=$(du -sb /shared/engineering | cut -f 1)
mkt=$(du -sb /shared/marketing   | cut -f 1)
ops=$(du -sb /shared/operations  | cut -f 1)
total=$((eng + mkt + ops))

echo "$(date '+%F %T'),$eng,$mkt,$ops,$total" >> "$CSV"
