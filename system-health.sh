#!/usr/bin/env bash
# Day 1 — Linux + Git (DevOps learn plan, Tue 1 Dec 2026)
# Prints disk, CPU and memory, appends a timestamped line to system-health.log
# Usage: chmod +x system-health.sh && ./system-health.sh
set -euo pipefail

LOG_FILE="$(dirname "$0")/system-health.log"
NOW="$(date '+%Y-%m-%d %H:%M:%S %Z')"

DISK_ROOT="$(df -h / | awk 'NR==2 {print $5 " used (" $3 " of " $2 ")"}')"
DISK_FREE="$(df -h / | awk 'NR==2 {print $4}')"
MEM="$(free -h | awk '/^Mem:/ {print $3 " used / " $2 " total (" $4 " free)"}')"
LOAD="$(uptime | awk -F'load average:' '{print $2}' | xargs)"
CPU_CORES="$(nproc)"
TOP_PROC="$(ps -eo pid,comm,%cpu,%mem --sort=-%cpu | head -4 | tail -n +2 | tr -s ' ' | sed 's/^ //')"

{
  echo "[$NOW] disk: $DISK_ROOT, free: $DISK_FREE | mem: $MEM | load:$LOAD | cores: $CPU_CORES"
  echo "[$NOW] top CPU processes:"
  echo "$TOP_PROC" | sed "s/^/[$NOW]   /"
} | tee -a "$LOG_FILE"

echo "Logged to $LOG_FILE"
