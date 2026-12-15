#!/usr/bin/env bash
# Disk usage for waybar: "used/total GB" (matches ram.sh style)
df -B1 --output=size,used,avail,pcent,target / | awk 'NR==2 {
  gb=1073741824; pct=$4+0
  cls = pct>=90 ? "critical" : (pct>=70 ? "warning" : "normal")
  tip = sprintf("%s · %d%% used · %.1f GB free", $5, pct, $3/gb)
  printf "{\"text\":\"%.1f/%.0f GB\",\"tooltip\":\"%s\",\"class\":\"%s\",\"percentage\":%d}\n", $2/gb, $1/gb, tip, cls, pct
}'
