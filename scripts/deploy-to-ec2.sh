#!/bin/bash
# deploy-to-ec2.sh: sync scripts/, data/ and verify-ec2.sh to the EC2 instance
# Author:  Nazeri
# Created: 02.12.2026
# Usage:   bash scripts/deploy-to-ec2.sh [--dry-run] [--help]
# Notes:   Runs on the host. Docs are NOT synced (they need sudo on EC2).

set -eo pipefail

HOST="cloudbyte-ec2"
REMOTE_DIR="~/cloud-course/linux-project"
REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
DRY_RUN=0

usage() {
    cat <<EOF
  Usage: bash scripts/deploy-to-ec2.sh [--dry-run] [--help]

  Syncs scripts/, data/ and verify-ec2.sh to $HOST:$REMOTE_DIR/

  --dry-run   Show what would run; touch nothing on EC2
  --help      Show this message
EOF
}

while [ $# -gt 0 ]; do
    case "$1" in
        --dry-run) DRY_RUN=1 ;;
        --help)    usage; exit 0 ;;
        *)         echo "Error: unknown argument '$1'" >&2; usage >&2; exit 1 ;;
    esac
    shift
done

run() {
    if [ "$DRY_RUN" -eq 1 ]; then
        printf '[dry-run] '; printf '%q ' "$@"; echo
    else
        "$@"
    fi
}

cd "$REPO_ROOT"

echo "Deploying to $HOST ..."
run ssh "$HOST" 'mkdir -p ~/cloud-course/linux-project'
run scp -r scripts "$HOST:$REMOTE_DIR/"
run scp -r data "$HOST:$REMOTE_DIR/"
run scp 06-verify-ec2.sh "$HOST:$REMOTE_DIR/"
echo "Done."
