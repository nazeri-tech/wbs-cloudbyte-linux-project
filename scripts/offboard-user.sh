#!/bin/bash
# offboard-user.sh: CloudByte user offboarding
# Author: Nazeri
# Created: 2026-11-30
# Purpose: Archive a leaving user's home, delete the account, then
#          remove the home directory (three separate steps).
# Usage: sudo bash scripts/offboard-user.sh

set -eo pipefail

if [ "$EUID" -ne 0 ]; then
    echo "Error: run with sudo." >&2
    echo "Hint: sudo bash $0" >&2
    exit 1
fi

ARCHIVE_DIR=/shared/backups/offboarded-users

confirm() {
    local prompt="$1"
    read -rp "$prompt [y/N] " reply
    case "$reply" in
        y|Y|yes|Yes) return 0 ;;
        *)           return 1 ;;
    esac
}

read -rp "Username to offboard: " username

if [ -z "$username" ] || ! id "$username" > /dev/null 2>&1; then
    echo "Error: user '$username' does not exist." >&2
    exit 1
fi

if [ "$(id -u "$username")" -lt 1000 ]; then
    echo "Error: refusing to offboard a system account." >&2
    exit 1
fi

ARCHIVE="$ARCHIVE_DIR/$username-$(date +%F).tar.gz"

if ! confirm "Archive /home/$username to $ARCHIVE, delete the account and remove the home directory?"; then
    echo "Cancelled."
    exit 0
fi

mkdir -p "$ARCHIVE_DIR"
chmod 700 "$ARCHIVE_DIR"
chmod g-s "$ARCHIVE_DIR"
chown root:root "$ARCHIVE_DIR"

echo "Step 1/3: archiving home directory..."
tar -czf "$ARCHIVE" -C /home "$username"

echo "Step 2/3: deleting account..."
userdel "$username"

echo "Step 3/3: removing home directory..."
rm -rf "/home/$username"

echo "Offboarded $username. Archive: $ARCHIVE"
