#!/usr/bin/env bash
# Wait until there is enough free RAM and disk before a heavy command.
# Usage: tools/ramgate.sh [build]   exit 0 = go, exit 75 = still low (run again).
# Never kills or modifies any process.
repo="$(cd "$(dirname "$0")/.." && pwd)"
need_kb=$((1800 * 1024))
[ "$1" = "build" ] && need_kb=$((2200 * 1024))
need_disk_kb=$((4 * 1024 * 1024))
deadline=$((SECONDS + 540))
while :; do
  mem=$(awk '/^MemAvailable:/{print $2}' /proc/meminfo)
  disk=$(df -Pk "$repo" | awk 'NR==2{print $4}')
  [ "$mem" -ge "$need_kb" ] && [ "$disk" -ge "$need_disk_kb" ] && exit 0
  echo "PAUSED: low RAM/disk (RAM ${mem}kB, disk ${disk}kB)"
  if [ $((SECONDS + 300)) -gt "$deadline" ]; then sleep $((deadline > SECONDS ? deadline - SECONDS : 0)); exit 75; fi
  sleep 300
done
