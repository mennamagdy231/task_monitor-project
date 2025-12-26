#!/bin/bash
# Get current timestamp
TIMESTAMP=$(date '+%Y-%m-%d %H:%M:%S')
ISO_TIMESTAMP=$(date -Is)

#CPU USAGE
CPU_USAGE=$(top -bn1 | grep "Cpu(s)" | awk '{print $2}' | cut -d'%' -f1 2>/dev/null || echo "0")

#MEMORY USAGE
MEM_TOTAL_KB=$(grep MemTotal /proc/meminfo | awk '{print $2}' 2>/dev/null || echo "0")
MEM_AVAILABLE_KB=$(grep MemAvailable /proc/meminfo | awk '{print $2}' 2>/dev/null || echo "0")
MEM_USED_KB=$((MEM_TOTAL_KB - MEM_AVAILABLE_KB))
MEM_PERCENT=$(echo "scale=2; ($MEM_USED_KB * 100) / $MEM_TOTAL_KB" | bc 2>/dev/null || echo "0")

#DISK USAGE
DISK_INFO=$(df -k / 2>/dev/null | tail -1)
DISK_TOTAL=$(echo $DISK_INFO | awk '{print $2}' 2>/dev/null || echo "0")
DISK_USED=$(echo $DISK_INFO | awk '{print $3}' 2>/dev/null || echo "0")
DISK_PERCENT=$(df -h / 2>/dev/null | tail -1 | awk '{print $5}' | tr -d '%' 2>/dev/null || echo "0")

#LOAD AVERAGE
LOAD_AVG=$(uptime 2>/dev/null | awk -F'load average:' '{print $2}' | xargs || echo "0.00, 0.00, 0.00")

#UPTIME
UPTIME_SECONDS=$(cat /proc/uptime 2>/dev/null | awk '{print $1}' || echo "0")
UPTIME_FORMATTED=$(uptime -p 2>/dev/null | sed 's/up //' || echo "0 seconds")

#PROCESS COUNT
PROCESS_COUNT=$(ps -e 2>/dev/null | wc -l || echo "0")

#NETWORK STATS
NETWORK_INTERFACE=$(ip route show default 2>/dev/null | awk '/default/ {print $5}' | head -1 || echo "unknown")
if [ "$NETWORK_INTERFACE" != "unknown" ]; then
    NETWORK_DATA=$(cat /proc/net/dev 2>/dev/null | grep "$NETWORK_INTERFACE:" || echo "")
    RX_BYTES=$(echo $NETWORK_DATA | awk '{print $2}' 2>/dev/null || echo "0")
    TX_BYTES=$(echo $NETWORK_DATA | awk '{print $10}' 2>/dev/null || echo "0")
else
    RX_BYTES=0
    TX_BYTES=0
fi

# Create JSON output - NO TEXT, ONLY JSON
cat << EOF
{
  "timestamp": "$ISO_TIMESTAMP",
  "collection_time": "$TIMESTAMP",
  "cpu": {
    "usage_percent": $CPU_USAGE
  },
  "memory": {
    "total_kb": $MEM_TOTAL_KB,
    "used_kb": $MEM_USED_KB,
    "available_kb": $MEM_AVAILABLE_KB,
    "usage_percent": $MEM_PERCENT,
    "total_gb": "$(echo "scale=2; $MEM_TOTAL_KB / 1024 / 1024" | bc 2>/dev/null || echo "0")",
    "used_gb": "$(echo "scale=2; $MEM_USED_KB / 1024 / 1024" | bc 2>/dev/null || echo "0")"
  },
  "disk": {
    "total_kb": $DISK_TOTAL,
    "used_kb": $DISK_USED,
    "usage_percent": $DISK_PERCENT,
    "total_gb": "$(echo "scale=2; $DISK_TOTAL / 1024 / 1024" | bc 2>/dev/null || echo "0")",
    "used_gb": "$(echo "scale=2; $DISK_USED / 1024 / 1024" | bc 2>/dev/null || echo "0")"
  },
  "system": {
    "load_average": "$LOAD_AVG",
    "uptime_seconds": $UPTIME_SECONDS,
    "uptime_formatted": "$UPTIME_FORMATTED",
    "process_count": $PROCESS_COUNT
  },
  "network": {
    "interface": "$NETWORK_INTERFACE",
    "rx_bytes": $RX_BYTES,
    "tx_bytes": $TX_BYTES,
    "rx_mb": "$(echo "scale=2; $RX_BYTES / 1024 / 1024" | bc 2>/dev/null || echo "0")",
    "tx_mb": "$(echo "scale=2; $TX_BYTES / 1024 / 1024" | bc 2>/dev/null || echo "0")"
  }
}
EOF