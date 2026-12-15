#!/usr/bin/env bash
# RAM usage for waybar: "<icon> used/total GB TYPE"
type=$(udevadm info -q property -p /sys/devices/virtual/dmi/id 2>/dev/null \
       | sed -n 's/^MEMORY_DEVICE_[0-9]*_TYPE=//p' | grep -vi unknown | head -n1)
speed=$(udevadm info -q property -p /sys/devices/virtual/dmi/id 2>/dev/null \
       | sed -n 's/^MEMORY_DEVICE_[0-9]*_SPEED_MTS=//p' | head -n1)
awk -v type="${type:-RAM}" -v speed="$speed" '
/^MemTotal:/     {t=$2}
/^MemAvailable:/ {a=$2}
END {
  u=(t-a)/1048576; tot=t/1048576; pct=int((t-a)*100/t)
  cls = pct>=90 ? "critical" : (pct>=70 ? "warning" : "normal")
  tip = sprintf("%s%s · %d%% used · %.1f GB free", type, (speed? " " speed " MT/s":""), pct, a/1048576)
  printf "{\"text\":\"%.1f/%.0f GB\",\"tooltip\":\"%s\",\"class\":\"%s\",\"percentage\":%d}\n", u, tot, tip, cls, pct
}' /proc/meminfo
