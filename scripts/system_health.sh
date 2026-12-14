#!/usr/bin/env bash

THRESHOLD=80
LOG_FILE="system_health.log"

log_alert() {
    local message="[$(date '+%Y-%m-%d %H:%M:%S')] ALERT: $1"
    echo "$message" | tee -a "$LOG_FILE"
}

CPU_USAGE=$(top -bn1 | grep "Cpu(s)" | awk '{print int($2 + $4)}')
if [ "$CPU_USAGE" -gt "$THRESHOLD" ]; then
    log_alert "High CPU usage detected: ${CPU_USAGE}%"
fi

MEM_USAGE=$(free | awk '/Mem:/ {printf("%.0f", $3/$2 * 100)}')
if [ "$MEM_USAGE" -gt "$THRESHOLD" ]; then
    log_alert "High Memory usage detected: ${MEM_USAGE}%"
fi

DISK_USAGE=$(df / | awk 'NR==2 {print $5}' | sed 's/%//')
if [ "$DISK_USAGE" -gt "$THRESHOLD" ]; then
    log_alert "High Disk usage detected: ${DISK_USAGE}%"
fi

PROC_COUNT=$(ps -e --no-headers | wc -l)
echo "[$(date '+%Y-%m-%d %H:%M:%S')] INFO: CPU=${CPU_USAGE}%, MEM=${MEM_USAGE}%, DISK=${DISK_USAGE}%, Processes=${PROC_COUNT}"
