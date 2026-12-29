
#!/bin/bash

# ==========================================
# Linux Server Performance Monitoring
# Script: server-stats.sh
# ==========================================

echo "=========================================="
echo "       LINUX SERVER PERFORMANCE STATS"
echo "=========================================="

# 1. CPU Usage
echo ""
echo "========== CPU USAGE =========="

CPU_IDLE=$(top -bn1 | grep "Cpu(s)" | awk '{print $8}' | cut -d'%' -f1)

if [[ -n "$CPU_IDLE" ]]; then
    CPU_USAGE=$(awk -v idle="$CPU_IDLE" 'BEGIN {printf "%.2f", 100-idle}')
    echo "Total CPU Usage: ${CPU_USAGE}%"
else
    echo "CPU usage unavailable"
fi

# 2. Memory Usage
echo ""
echo "========== MEMORY USAGE =========="

free -m | awk '
/^Mem:/ {
    total=$2
    used=$3
    available=$7
    percent=(total > 0 ? used/total*100 : 0)

    printf "Total Memory:     %d MB\n", total
    printf "Used Memory:      %d MB\n", used
    printf "Available Memory: %d MB\n", available
    printf "Memory Usage:     %.2f%%\n", percent
}'

# 3. Disk Usage
echo ""
echo "========== DISK USAGE =========="

df -h -x tmpfs -x devtmpfs

echo ""
echo "========== DISK SUMMARY =========="

df -h -x tmpfs -x devtmpfs --output=size,used,avail,pcent,target |
awk 'NR > 1 {
    printf "Mount: %-20s Total: %-8s Used: %-8s Free: %-8s Usage: %s\n",
    $5, $1, $2, $3, $4
}'

# 4. Top 5 CPU Processes
echo ""
echo "========== TOP 5 CPU PROCESSES =========="

ps -eo pid,comm,%cpu --sort=-%cpu | head -n 6

# 5. Top 5 Memory Processes
echo ""
echo "========== TOP 5 MEMORY PROCESSES =========="

ps -eo pid,comm,%mem --sort=-%mem | head -n 6

# 6. Operating System
echo ""
echo "========== SYSTEM INFORMATION =========="

if [ -f /etc/os-release ]; then
    . /etc/os-release
    echo "OS: $PRETTY_NAME"
fi

# 7. Uptime
echo ""
echo "========== SERVER UPTIME =========="

uptime -p

# 8. Load Average
echo ""
echo "========== LOAD AVERAGE =========="

uptime

# 9. Logged-in Users
echo ""
echo "========== LOGGED-IN USERS =========="

who

echo ""
echo "=========================================="
echo "       SERVER MONITORING COMPLETED"
echo "=========================================="
