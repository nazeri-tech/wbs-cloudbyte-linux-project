#!/bin/bash
# scratch-clock.sh: throwaway cron warmup script.
# Appends a timestamped tick to /tmp/scratch-clock.log every time it runs.

set -eo pipefail

echo "Tick at $(date)" >> /tmp/scratch-clock.log

# * * * * * /host/scripts/scratch-clock.sh >> /tmp/scratch-clock.log 2>&1
