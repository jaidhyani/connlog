#!/bin/bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"

echo "Installing connlog..."

sudo cp "$SCRIPT_DIR/connlog" /usr/local/bin/connlog
sudo chmod +x /usr/local/bin/connlog

sudo cp "$SCRIPT_DIR/connlog.service" /etc/systemd/system/connlog.service
sudo systemctl daemon-reload
sudo systemctl enable --now connlog

echo "Done. Logging to /var/log/connlog.db"
echo "Check status: sudo systemctl status connlog"
echo "Query: sudo sqlite3 /var/log/connlog.db 'SELECT * FROM connections ORDER BY ts DESC LIMIT 10;'"
