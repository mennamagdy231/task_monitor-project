#!/bin/bash

echo "  TASK MONITOR - Cron Job Setup"
echo ""

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"
COLLECT_SCRIPT="$SCRIPT_DIR/collect-metrics.sh"
CRON_LOG="$PROJECT_ROOT/logs/cron.log"

if [ ! -f "$COLLECT_SCRIPT" ]; then
    echo "ERROR: collect-metrics.sh not found!"
    echo "Make sure all scripts are in: $SCRIPT_DIR"
    exit 1
fi

chmod +x "$COLLECT_SCRIPT"
echo "Made scripts executable"

mkdir -p "$PROJECT_ROOT/logs"
echo "Created logs directory"

echo ""
echo "Setting up cron job to run every minute..."

(crontab -l 2>/dev/null | grep -v "collect-metrics.sh") | crontab -

(crontab -l 2>/dev/null; echo "# Task Monitor - Collect metrics every minute") | crontab -
(crontab -l 2>/dev/null; echo "* * * * * $COLLECT_SCRIPT >> $CRON_LOG 2>&1") | crontab -

if ! systemctl is-active --quiet cron 2>/dev/null; then
    echo "Starting cron service..."
    sudo service cron start
fi

echo ""
echo "CRON JOB SETUP COMPLETE!"
echo ""
echo "Schedule: Runs every minute"
echo "Script: $COLLECT_SCRIPT"
echo "Log file: $CRON_LOG"
echo ""
echo "To check cron jobs:"
echo "crontab -l"
echo ""
echo "To check cron logs:"
echo "tail -f $CRON_LOG"
echo ""
echo "To stop the cron job:"
echo "crontab -e  # Then remove the line with collect-metrics.sh"
echo ""
echo "To test immediately:"
echo "  ./scripts/collect-metrics.sh"
echo ""