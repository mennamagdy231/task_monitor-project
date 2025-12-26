#!/bin/bash

DATE=$(date +"%Y-%m-%d")
REPORT_HTML="/reports/report_$DATE.html"
REPORT_MD="/reports/report_$DATE.md"

CPU=$(jq '.system.cpu.usage_percent' /data/metrics.json)
MEM=$(jq '.system.memory.usage_percent' /data/metrics.json)
DISK=$(jq '.system.disk.usage_percent' /data/metrics.json)

# HTML Report
cat <<EOF > "$REPORT_HTML"
<h1>Daily Report – $DATE</h1>
<h2>System Metrics</h2>
<p><b>CPU:</b> $CPU%</p>
<p><b>Memory:</b> $MEM%</p>
<p><b>Disk:</b> $DISK%</p>

<h2>Alerts</h2>
<pre>$(jq '.alerts' /data/metrics.json)</pre>

<h2>Snapshot</h2>
<pre>$(jq '.' /data/metrics.json)</pre>
EOF
# Markdown Report
cat <<EOF > "$REPORT_MD"
# Daily Report – $DATE
## System Metrics
- CPU: $CPU%
- Memory: $MEM%
- Disk: $DISK%
## Alerts
\`\`\`json
$(jq '.alerts' /data/metrics.json)
\`\`\`
## Snapshot
\`\`\`json
$(jq '.' /data/metrics.json)
\`\`\`
EOF

echo "Report generated: $REPORT_HTML and $REPORT_MD"
