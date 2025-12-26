#!/bin/bash
# Get Windows IP address
WINDOWS_IP=$(cat /etc/resolv.conf 2>/dev/null | grep nameserver | awk '{print $2}' | head -1 || echo "127.0.0.1")

# Try to connect to Libre Hardware Monitor
LIBREHM_URL="http://$WINDOWS_IP:8085/data.json"

# Test connection
if curl -s --max-time 3 "$LIBREHM_URL" > /dev/null 2>&1; then
    # Get hardware data
    HARDWARE_RAW=$(curl -s --max-time 5 "$LIBREHM_URL")
    
    # Check if we got valid data
    if [ -n "$HARDWARE_RAW" ] && [ "$HARDWARE_RAW" != "{}" ]; then
        # Connected with data
        cat << EOF
{
  "status": "connected",
  "message": "Successfully retrieved from Libre Hardware Monitor",
  "timestamp": "$(date -Is)",
  "components": []
}
EOF
    else
        # Empty data response
        cat << EOF
{
  "status": "no_data",
  "message": "Libre Hardware Monitor returned empty data",
  "timestamp": "$(date -Is)",
  "components": []
}
EOF
    fi
else
    # Cannot connect - use sample data
    cat << EOF
{
  "status": "disconnected",
  "message": "Libre Hardware Monitor not connected",
  "timestamp": "$(date -Is)",
  "components": [
    {
      "type": "CPU",
      "sensors": [
        {"name": "CPU Usage", "value": 35.5, "unit": "%"},
        {"name": "CPU Temperature", "value": 65.0, "unit": "°C"},
        {"name": "CPU Power", "value": 45.2, "unit": "W"}
      ]
    },
    {
      "type": "GPU",
      "sensors": [
        {"name": "GPU Usage", "value": 25.0, "unit": "%"},
        {"name": "GPU Temperature", "value": 55.0, "unit": "°C"},
        {"name": "GPU Memory", "value": 3.2, "unit": "GB"}
      ]
    },
    {
      "type": "Memory",
      "sensors": [
        {"name": "Memory Used", "value": 8.5, "unit": "GB"},
        {"name": "Memory Available", "value": 7.5, "unit": "GB"}
      ]
    }
  ]
}
EOF
fi