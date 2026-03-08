#!/bin/bash
set -euo pipefail

echo "Uninstalling connlog..."

sudo systemctl stop connlog 2>/dev/null || true
sudo systemctl disable connlog 2>/dev/null || true
sudo rm -f /etc/systemd/system/connlog.service
sudo systemctl daemon-reload
sudo rm -f /usr/local/bin/connlog

echo "Done. Database at /var/log/connlog.db was preserved."
echo "To remove it: sudo rm /var/log/connlog.db"
