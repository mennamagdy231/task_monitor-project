#!/bin/bash
echo "Setting up task monitor project dependencies"
echo "updating package list..."
sudo apt update
echo "installing required tools..."
sudo apt install -y jq curl cron sysstat lm-sensors bc
echo ""
echo "dependencies installed successfully"
echo "- jq for JSON processing"
echo "- curl for HTTP requests"
echo "- cron for scheduling"
echo "- sysstat for system metrics"
echo "- lm-sensors for temperature"
echo "- bc for calculations"