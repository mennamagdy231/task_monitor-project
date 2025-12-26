#!/bin/bash

DATE=$(date '+%Y-%m-%d')
OUTPUT="reports/report_$DATE.html"

AVG_CPU=$(jq '[.system.cpu.usage_percent] | add / length' history/*.json | tail -1)
AVG_MEM=$(jq '[.system.memory.usage_percent] | add / length' history/*.json | tail -1)
AVG_DISK=$(jq '[.system.disk.usage_percent] | add / length' history/*.json | tail -1)

cat << EOF > $OUTPUT
<!DOCTYPE html>
<html>
<head>
  <title>Daily System Report - $DATE</title>
  <style>
    body { font-family: Arial; padding: 30px; }
    h1 { color: #333; }
    .card { background:#f4f4f4; padding:20px; margin:10px 0; }
  </style>
</head>
<body>
<h1>Task Monitor – Daily Report</h1>
<p>Date: $DATE</p>

<div class="card">Average CPU Usage: ${AVG_CPU:-N/A}%</div>
<div class="card">Average Memory Usage: ${AVG_MEM:-N/A}%</div>
<div class="card">Average Disk Usage: ${AVG_DISK:-N/A}%</div>

<p>Generated automatically.</p>
</body>
</html>
EOF

echo "Daily report generated: $OUTPUT"