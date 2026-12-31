#!/system/bin/sh
# Module removed: clocks back to normal.
echo "1 -1" > /proc/ppm/policy/hard_userlimit_min_cpu_freq 2>/dev/null
echo "2 -1" > /proc/ppm/policy/hard_userlimit_min_cpu_freq 2>/dev/null
rm -f /data/adb/gpd-emu-boost.conf /dev/gpd-emu-boost.status
