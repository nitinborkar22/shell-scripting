#!/bin/bash
# =========================================================
# Script Name: system_admin_tool.sh
# Author: ChatGPT GPT-5
# Description: All-in-one shell script demonstrating
#              real-world admin tasks + all shell concepts.
# =========================================================

# ==== GLOBAL CONFIG ====
LOG_FILE="/var/log/system_admin_tool.log"
EMAIL_TO="admin@example.com"
THRESHOLD_CPU=80
THRESHOLD_MEM=80
THRESHOLD_DISK=80

sudo mkdir -p /var/log
sudo touch "$LOG_FILE"

log_msg() {
  echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1" | tee -a "$LOG_FILE"
}

send_email() {
  local subject="$1"
  local body="$2"
  echo "<html><body><pre>${body}</pre></body></html>" | mail -a "Content-Type: text/html" -s "$subject" "$EMAIL_TO"
}

check_system_health() {
  log_msg "Running system health check..."
  CPU_USAGE=$(top -bn1 | grep "Cpu(s)" | awk '{print 100 - $8"%"}' | cut -d. -f1)
  CPU_INT=${CPU_USAGE%%%}
  MEM_USAGE=$(free | awk '/Mem/{printf("%.0f"), $3/$2 * 100.0}')
  DISK_USAGE=$(df / | awk 'END{print $5}' | sed 's/%//')
  REPORT="<h2>🖥️ System Health Report</h2><table border=1 cellpadding=8>
          <tr><th>Metric</th><th>Usage (%)</th></tr>
          <tr><td>CPU</td><td>${CPU_INT}%</td></tr>
          <tr><td>Memory</td><td>${MEM_USAGE}%</td></tr>
          <tr><td>Disk</td><td>${DISK_USAGE}%</td></tr></table>"
  ALERT=""
  if [ "$CPU_INT" -gt "$THRESHOLD_CPU" ]; then ALERT+="⚠️ High CPU Usage: ${CPU_INT}%\n"; fi
  if [ "$MEM_USAGE" -gt "$THRESHOLD_MEM" ]; then ALERT+="⚠️ High Memory Usage: ${MEM_USAGE}%\n"; fi
  if [ "$DISK_USAGE" -gt "$THRESHOLD_DISK" ]; then ALERT+="⚠️ Disk Almost Full: ${DISK_USAGE}%\n"; fi
  log_msg "CPU: $CPU_INT% | MEM: $MEM_USAGE% | DISK: $DISK_USAGE%"
  if [ -n "$ALERT" ]; then
    log_msg "Sending alert email..."
    send_email "🚨 System Alert" "${REPORT}\n\n${ALERT}"
  else
    log_msg "System within normal limits."
  fi
}

rotate_logs() {
  log_msg "Rotating old logs..."
  MAX_SIZE=5000
  FILE_SIZE=$(stat -c%s "$LOG_FILE")
  if (( FILE_SIZE > MAX_SIZE )); then
      mv "$LOG_FILE" "$LOG_FILE.$(date +%Y%m%d_%H%M%S)"
      touch "$LOG_FILE"
      log_msg "Old log archived."
  else
      log_msg "Log size within limits."
  fi
}

file_operations() {
  echo "Enter filename: "
  read FILENAME
  echo "Creating file $FILENAME..."
  echo "Shell script learning example" > "$FILENAME"
  date >> "$FILENAME"
  cat "$FILENAME"
}

array_and_loop_demo() {
  SERVERS=("web01" "db01" "cache01" "api01")
  log_msg "Checking connectivity to servers..."
  for srv in "${SERVERS[@]}"; do
    ping -c1 "$srv" &>/dev/null && echo "$srv ✅" || echo "$srv ❌"
  done
}

menu() {
  clear
  echo "========================================"
  echo "     🧠 SYSTEM ADMIN TOOLKIT v1.0"
  echo "========================================"
  echo "1. Check System Health"
  echo "2. Rotate Logs"
  echo "3. File Operations"
  echo "4. Array & Loop Demo"
  echo "5. Monitor in Background (Daemon Mode)"
  echo "6. Exit"
  echo "========================================"
}

background_monitor() {
  log_msg "Starting background monitoring every 10 mins..."
  while true; do
      check_system_health
      rotate_logs
      sleep 600
  done
}

while true; do
  menu
  read -p "Enter your choice [1-6]: " choice
  case $choice in
    1) check_system_health ;;
    2) rotate_logs ;;
    3) file_operations ;;
    4) array_and_loop_demo ;;
    5) background_monitor ;;
    6) log_msg "Exiting script. Goodbye!"; exit 0 ;;
    *) echo "Invalid option. Try again." ;;
  esac
  read -p "Press [Enter] to continue..."
done
