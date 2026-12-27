#!/usr/bin/env bash
# Checks CPU, memory, disk and process count; logs an alert when a limit is exceeded.
CPU_LIMIT=${CPU_LIMIT:-80}
MEM_LIMIT=${MEM_LIMIT:-80}
DISK_LIMIT=${DISK_LIMIT:-80}
PROC_LIMIT=${PROC_LIMIT:-300}
LOG_FILE=${LOG_FILE:-system_health.log}

log() { echo "$(date '+%F %T') $*" | tee -a "$LOG_FILE"; }

check() {  # name value limit unit
    if (( $2 > $3 )); then
        log "ALERT: $1 is $2$4 (limit $3$4)"
    else
        log "OK: $1 is $2$4"
    fi
}

# Prints total and idle CPU time since boot
cpu_times() { awk '/^cpu /{print $2+$3+$4+$5+$6+$7+$8+$9, $5+$6}' /proc/stat; }

read -r total1 idle1 < <(cpu_times)
sleep 1
read -r total2 idle2 < <(cpu_times)
dt=$(( total2 - total1 ))
cpu=0
(( dt > 0 )) && cpu=$(( 100 * (dt - (idle2 - idle1)) / dt ))

mem=$(awk '/^MemTotal/{t=$2} /^MemAvailable/{a=$2} END{printf "%d", (t-a)*100/t}' /proc/meminfo)
disk=$(df -P / | awk 'NR==2{sub("%","",$5); print $5}')
procs=$(ps -e --no-headers | wc -l)

check "CPU usage" "$cpu" "$CPU_LIMIT" "%"
check "Memory usage" "$mem" "$MEM_LIMIT" "%"
check "Disk usage" "$disk" "$DISK_LIMIT" "%"
check "Running processes" "$procs" "$PROC_LIMIT" ""

log "Top 5 processes by CPU:"
ps -eo pid,comm,%cpu,%mem --sort=-%cpu | head -n 6 | tee -a "$LOG_FILE"
