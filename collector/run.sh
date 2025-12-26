#!/bin/bash

echo "Collector running..."

# Make scripts executable if they exist
chmod +x /scripts/*.sh 2>/dev/null
[ -f /scripts/generate-daily-report.sh ] && chmod +x /scripts/generate-daily-report.sh

while true; do
    echo "Collecting metrics..."

    # Run collector only if it exists
    if [ -f /scripts/collect-metrics.sh ]; then
        /scripts/collect-metrics.sh
    else
        echo "collect-metrics.sh not found, skipping"
        sleep 60
        continue
    fi

    TIMESTAMP=$(date '+%Y-%m-%d_%H-%M-%S')

    if [ -f /web-dashboard/data/metrics.json ]; then
        cp /web-dashboard/data/metrics.json "/history/metrics_$TIMESTAMP.json"
    else
        echo "metrics.json not found, skipping"
        sleep 60
        continue
    fi

    CPU=$(jq -r '.system.cpu.usage_percent // 0' /web-dashboard/data/metrics.json)
    MEM=$(jq -r '.system.memory.usage_percent // 0' /web-dashboard/data/metrics.json)
    DISK=$(jq -r '.system.disk.usage_percent // 0' /web-dashboard/data/metrics.json)

ALERTS=""

if (( $(echo "$CPU > 80" | bc -l) )); then
  ALERTS+="CPU usage high ($CPU%)\n"
fi

if (( $(echo "$MEM > 80" | bc -l) )); then
  ALERTS+="Memory usage high ($MEM%)\n"
fi

if (( $(echo "$DISK > 90" | bc -l) )); then
  ALERTS+="Disk usage high ($DISK%)\n"
fi

if [ -n "$ALERTS" ]; then
  echo -e "$(date):\n$ALERTS" >> /history/alerts.log
fi

    curl -s -XPOST "http://${INFLUX_HOST}:${INFLUX_PORT}/write?db=task_monitor" \
      --data-binary "system_metrics cpu=$CPU,memory=$MEM,disk=$DISK"

    sleep 60
done