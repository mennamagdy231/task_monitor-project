#!/bin/bash

echo "  TASK MONITOR - Main Collection Script"
echo ""
# script directory
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"
DATA_FILE="$PROJECT_ROOT/web-dashboard/data/metrics.json"
LOG_DIR="$PROJECT_ROOT/logs"
LOG_FILE="$LOG_DIR/collection.log"
# Create necessary directories
mkdir -p "$(dirname "$DATA_FILE")"
mkdir -p "$LOG_DIR"
# Log function
log_message() {
    local message="$1"
    local timestamp=$(date '+%Y-%m-%d %H:%M:%S')
    echo "[$timestamp] $message" >> "$LOG_FILE"
    echo "$message"
}
echo "Starting data collection..."
log_message "=== Starting new collection run ==="
#Collect system metrics
echo "[1/4] Collecting system metrics..."
log_message "Collecting system metrics..."
SYSTEM_DATA=$("$SCRIPT_DIR/system-metrics.sh")
if [ $? -ne 0 ]; then
    echo "Failed to collect system metrics"
    SYSTEM_DATA='{"error": "Failed to collect system metrics"}'
    log_message "WARNING: System metrics collection failed"
fi
#Collect hardware metrics
echo "[2/4] Collecting hardware metrics..."
log_message "Collecting hardware metrics..."
HARDWARE_DATA=$("$SCRIPT_DIR/hardware-metrics.sh")
if [ $? -ne 0 ]; then
    echo "Failed to collect hardware metrics"
    HARDWARE_DATA='{"error": "Failed to collect hardware metrics"}'
    log_message "WARNING: Hardware metrics collection failed"
fi
#Check for alerts
echo "[3/4] Checking for system alerts..."
log_message "Checking for alerts..."
# Extract CPU usage from system data for alerts
CPU_USAGE=$(echo "$SYSTEM_DATA" | grep -o '"usage_percent":[0-9.]*' | cut -d':' -f2)
ALERTS="[]"

if [ -n "$CPU_USAGE" ]; then
    if (( $(echo "$CPU_USAGE > 90" | bc -l) )); then
        ALERTS='["CRITICAL: CPU usage is very high ('$CPU_USAGE'%)"]'
        log_message "ALERT: High CPU usage detected: $CPU_USAGE%"
    elif (( $(echo "$CPU_USAGE > 80" | bc -l) )); then
        ALERTS='["WARNING: CPU usage is high ('$CPU_USAGE'%)"]'
        log_message "WARNING: High CPU usage: $CPU_USAGE%"
    fi
fi
#Combine all data
echo "[4/4] Creating final JSON file..."
log_message "Creating final JSON output"
# Create final JSON
cat > "$DATA_FILE" << EOF
{
  "metadata": {
    "project": "Task Monitor",
    "version": "1.0",
    "collection_timestamp": "$(date -Is)",
    "collection_time_human": "$(date '+%Y-%m-%d %H:%M:%S')"
  },
  "status": {
    "system_collection": "$(if [ "$SYSTEM_DATA" != '{"error": "Failed to collect system metrics"}' ]; then echo "success"; else echo "failed"; fi)",
    "hardware_collection": "$(if echo "$HARDWARE_DATA" | grep -q '"status":"connected"'; then echo "connected"; elif echo "$HARDWARE_DATA" | grep -q '"status":"disconnected"'; then echo "disconnected"; else echo "failed"; fi)",
    "alerts_found": "$(if [ "$ALERTS" != "[]" ]; then echo "yes"; else echo "no"; fi)"
  },
  "system": $SYSTEM_DATA,
  "hardware": $HARDWARE_DATA,
  "alerts": $ALERTS
}
EOF
# Validate JSON
if command -v jq &> /dev/null; then
    echo "Validating JSON..."
    jq . "$DATA_FILE" > /dev/null 2>&1
    if [ $? -eq 0 ]; then
        echo "JSON validation passed"
        log_message "JSON validation passed"
    else
        echo "JSON validation failed"
        log_message "WARNING: JSON validation failed"
    fi
fi
echo ""
echo "DATA COLLECTION COMPLETED!"
echo ""
echo "Data saved to: web-dashboard/data/metrics.json"
echo "Log saved to: logs/collection.log"
echo ""
echo "System metrics: $(if [ "$SYSTEM_DATA" != '{"error": "Failed to collect system metrics"}' ]; then echo "Collected"; else echo "Failed"; fi)"
echo "Hardware metrics: $(if echo "$HARDWARE_DATA" | grep -q '"status":"connected"'; then echo "Connected"; elif echo "$HARDWARE_DATA" | grep -q '"status":"disconnected"'; then echo "Disconnected (using sample)"; else echo "Failed"; fi)"
echo "Alerts: $(if [ "$ALERTS" != "[]" ]; then echo "Found $(echo $ALERTS | jq '. | length' 2>/dev/null || echo 'some')"; else echo "None"; fi)"
echo ""
echo "1. cd web-dashboard"
echo "3. Open http://localhost:8000"
echo ""
log_message "Collection completed successfully"