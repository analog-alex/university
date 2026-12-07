#!/usr/bin/env bash

export PATH="/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin:$PATH"
export LANG="en_US.UTF-8"
export LC_ALL="en_US.UTF-8"

# CPU % across logical cores
NCPU="$(sysctl -n hw.ncpu 2>/dev/null || echo 1)"
CPU="$(ps -A -o %cpu 2>/dev/null | awk -v n="$NCPU" 'NR>1 {sum+=$1} END {v=int(sum/n + 0.5); if (v>100) v=100; printf "%d%%", v}')"

# Apple Silicon GPU utilization %
GPU_RAW="$(ioreg -r -d 1 -w 0 -c IOAccelerator 2>/dev/null | sed -n 's/.*"Device Utilization %"=\([0-9]*\).*/\1/p' | head -n 1)"
GPU="${GPU_RAW:-0}%"

# Free disk space on macOS Data volume (matches Finder base-10 GB)
DISK="$(df -H /System/Volumes/Data 2>/dev/null | awk 'NR==2 {print $4}')"
[ -z "$DISK" ] && DISK="$(df -H / 2>/dev/null | awk 'NR==2 {print $4}')"

sketchybar \
  --set sys_cpu label="$CPU" \
  --set sys_gpu label="$GPU" \
  --set sys_disk label="$DISK"