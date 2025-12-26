#!/bin/bash

REPORT_DIR="/home/jqfme_mimi-23/task-monitor/reports"
DATA_FILE="/home/jqfme_mimi-23/task-monitor/web-dashboard/data/metrics.json"
LOG_FILE="/home/jqfme_mimi-23/task-monitor/logs/collection.log"

mkdir -p "$REPORT_DIR"

TIMESTAMP=$(date -Iseconds)

CPU_USAGE=$(jq -r '.system.cpu.usage_percent // 0' "$DATA_FILE")
CPU_CORES=$(jq -r '.system.cpu.cores // 1' "$DATA_FILE")
LOAD1=$(jq -r '.system.load[0] // 0' "$DATA_FILE")
LOAD5=$(jq -r '.system.load[1] // 0' "$DATA_FILE")
LOAD15=$(jq -r '.system.load[2] // 0' "$DATA_FILE")

MEM_TOTAL=$(jq -r '.system.memory.total_kb' "$DATA_FILE")
MEM_USED=$(jq -r '.system.memory.used_kb' "$DATA_FILE")
MEM_FREE=$(jq -r '.system.memory.available_kb' "$DATA_FILE")
MEM_PERC=$(jq -r '.system.memory.usage_percent' "$DATA_FILE")

DISK_FS=$(jq -r '.system.disk.filesystem // "overlay"' "$DATA_FILE")
DISK_TOTAL=$(jq -r '.system.disk.total_kb' "$DATA_FILE")
DISK_USED=$(jq -r '.system.disk.used_kb' "$DATA_FILE")
DISK_FREE=$(jq -r '.system.disk.available_kb // 0' "$DATA_FILE")
DISK_PERC=$(jq -r '.system.disk.usage_percent' "$DATA_FILE")

NETWORK=$(jq -r '
  if .system.network == null then
    "<li>No network data available</li>"
  else
    "<li><b>\(.system.network.interface)</b>: RX=\(.system.network.rx_bytes)B TX=\(.system.network.tx_bytes)B</li>"
  end
' "$DATA_FILE")

ALERTS=$(tail -n 20 "$LOG_FILE" 2>/dev/null | sed 's/&/\&amp;/g')

cat <<EOF > "$REPORT_DIR/system-report.html"
<!DOCTYPE html>
<html>
<head>
  <title>System Monitor Report</title>
  <p><i>Metrics collected from Docker container running inside WSL.</i></p>
  <style>
    body { font-family: Arial; margin: 40px; }
    h1, h2 { border-bottom: 1px solid #ccc; }
    pre { background: #f5f5f5; padding: 10px; }
  </style>
</head>
<body>

<h1>System Monitor Report</h1>
<p><b>Generated:</b> $TIMESTAMP</p>

<h2>CPU</h2>
<ul>
  <li>Usage: <b>$CPU_USAGE%</b></li>
  <li>Cores: <b>$CPU_CORES</b></li>
  <li>Load Average: <b>$LOAD1 (1m), $LOAD5 (5m), $LOAD15 (15m)</b></li>
</ul>

<h2>Memory</h2>
<ul>
  <li>Total: $MEM_TOTAL KB</li>
  <li>Used: $MEM_USED KB</li>
  <li>Available: $MEM_FREE KB</li>
  <li>Usage: <b>$MEM_PERC%</b></li>
</ul>

<h2>Disk (Root)</h2>
<ul>
  <li>Filesystem: $DISK_FS</li>
  <li>Total: $DISK_TOTAL KB</li>
  <li>Used: $DISK_USED KB</li>
  <li>Available: $DISK_FREE KB</li>
  <li>Usage: <b>$DISK_PERC%</b></li>
</ul>

<h2>Network Interfaces</h2>
<ul>
$NETWORK
</ul>

<h2>Recent Alerts (last 20 lines)</h2>
<pre>
$ALERTS
</pre>

</body>
</html>
EOF

echo "Report generated: $REPORT_DIR/system-report.html"