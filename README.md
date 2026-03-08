# connlog

Lightweight TCP connection logger for Linux. Records every new connection to a sqlite database with interface, port, and process info.

~7MB RAM, no dependencies beyond Python 3.6+ and iproute2 (both standard on any modern Linux).

## Install

```bash
git clone https://github.com/jaidhyani/connlog.git
cd connlog
chmod +x install.sh
./install.sh
```

This installs the script to `/usr/local/bin/connlog`, sets up a systemd service, and starts logging to `/var/log/connlog.db`.

## Uninstall

```bash
./uninstall.sh
```

The database is preserved. Remove it manually with `sudo rm /var/log/connlog.db`.

## How it works

Every 10 seconds, connlog snapshots `ss -tnpH` (established TCP connections), diffs against what it's already seen, resolves the network interface via `ip route get`, and inserts new connections into sqlite.

Runs at the lowest CPU and IO priority (`nice 19`, `idle` IO class) with a 50MB memory cap.

Old records are pruned automatically (default: 90 days).

## Schema

```sql
CREATE TABLE connections (
    id INTEGER PRIMARY KEY,
    ts REAL NOT NULL,           -- unix timestamp
    proto TEXT NOT NULL,         -- "tcp"
    local_addr TEXT NOT NULL,
    local_port INTEGER NOT NULL,
    remote_addr TEXT NOT NULL,
    remote_port INTEGER NOT NULL,
    iface TEXT,                  -- network interface (e.g. "eth0", "tailscale0")
    process TEXT                 -- process name if available
);
```

## Example queries

```sql
-- recent connections
SELECT datetime(ts, 'unixepoch', 'localtime') as time,
       iface, local_port, remote_addr, process
FROM connections ORDER BY ts DESC LIMIT 20;

-- connections per interface
SELECT iface, count(*) FROM connections GROUP BY iface;

-- connections per port in the last hour
SELECT local_port, count(*) FROM connections
WHERE ts > unixepoch() - 3600
GROUP BY local_port ORDER BY count(*) DESC;

-- who's connecting to SSH
SELECT datetime(ts, 'unixepoch', 'localtime') as time,
       remote_addr, iface
FROM connections WHERE local_port IN (22, 2222)
ORDER BY ts DESC;

-- daily connection counts by interface
SELECT date(ts, 'unixepoch', 'localtime') as day,
       iface, count(*)
FROM connections GROUP BY day, iface ORDER BY day DESC;
```

## Options

```
connlog --db /path/to/db       # default: /var/log/connlog.db
connlog --interval 30          # poll every 30s instead of 10s
connlog --retention 30         # keep 30 days instead of 90
```

To change options for the systemd service, edit the `ExecStart` line:

```bash
sudo systemctl edit connlog
```

```ini
[Service]
ExecStart=
ExecStart=/usr/local/bin/connlog --interval 30 --retention 30
```

## License

Apache 2.0
