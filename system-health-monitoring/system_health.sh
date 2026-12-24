#!/bin/bash

# System Health Monitoring Script

# Configurable thresholds
CPU_LIMIT=${CPU_LIMIT:-80}
MEMORY_LIMIT=${MEMORY_LIMIT:-80}
DISK_LIMIT=${DISK_LIMIT:-80}
PROCESS_LIMIT=${PROCESS_LIMIT:-500}

# Log file configuration
LOG_FILE="${LOG_FILE:-$HOME/system_health.log}"

touch "$LOG_FILE"

# Send output to console and log file
exec > >(tee -a "$LOG_FILE") 2>&1

echo "=================================="
echo "     SYSTEM HEALTH REPORT"
echo "=================================="

echo "Date: $(date)"
echo "Hostname: $(hostname)"
echo "Log File: $LOG_FILE"
echo ""

# Collect system metrics

CPU=$(top -bn2 -d 1 | grep "Cpu(s)" | tail -1 | awk '{print int(100-$8)}')

MEMORY=$(free | awk '/Mem:/ {print int(($2-$7)/$2*100)}')

DISK=$(df / | awk 'NR==2 {gsub("%","",$5); print $5}')

PROCESSES=$(ps -e --no-headers | wc -l)

# CPU Monitoring

echo "CPU Usage: $CPU%"

if [ "$CPU" -gt "$CPU_LIMIT" ]; then
    echo "ALERT: CPU usage exceeded $CPU_LIMIT%"
else
    echo "STATUS: Normal"
fi

echo ""


# Memory Monitoring

echo "Memory Usage: $MEMORY%"

if [ "$MEMORY" -gt "$MEMORY_LIMIT" ]; then
    echo "ALERT: Memory usage exceeded $MEMORY_LIMIT%"
else
    echo "STATUS: Normal"
fi

echo ""

# Disk Monitoring

echo "Disk Usage: $DISK%"

if [ "$DISK" -gt "$DISK_LIMIT" ]; then
    echo "ALERT: Disk usage exceeded $DISK_LIMIT%"
else
    echo "STATUS: Normal"
fi

echo ""

# Process Monitoring

echo "Total Processes: $PROCESSES"

if [ "$PROCESSES" -gt "$PROCESS_LIMIT" ]; then
    echo "ALERT: Process count exceeded $PROCESS_LIMIT"
else
    echo "STATUS: Normal"
fi

echo ""

echo ""
echo "=================================="
echo "Monitoring Completed"
echo "=================================="
