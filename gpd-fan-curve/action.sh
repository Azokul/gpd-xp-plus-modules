#!/system/bin/sh
# The Action button in Magisk: Performance mode on/off, like GPD's own tile.
FLAG=/data/adb/gpd-fan-curve.perf
if [ -f "$FLAG" ]; then
  rm -f "$FLAG"; echo "Performance mode: OFF"
  echo "CPU clocks free again, fan back to the temperature curve."
else
  touch "$FLAG"; echo "Performance mode: ON"
  echo "CPU clusters pinned (stock: 1.8 / 2.35 / 2.6 GHz), fan at 90 % or more."
  echo "Turns itself off at 90 C CPU and after a reboot."
fi
sleep 3
echo; cat /dev/gpd-fan-curve.status 2>/dev/null || echo "(fan daemon not running?)"
