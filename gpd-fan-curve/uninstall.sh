#!/system/bin/sh
# Module removed: the fan goes back to GPD's tile.
st=$(grep 'name="set_quick_settings_chip_fan"' /data/system/users/0/settings_global.xml 2>/dev/null | sed -n 's/.* value="\([0-9]*\)".*/\1/p' | head -n 1)
case "$st" in
  0) lv=0 ;;
  2) lv=8 ;;
  *) lv=6 ;;
esac
echo "$lv" > /sys/class/fan_ctrl/fan_ctrl
echo "-1 -1 -1" > /proc/ppm/policy/ut_fix_freq_idx 2>/dev/null   # and the clocks too, if Performance was on
rm -f /data/adb/gpd-fan-curve.conf /data/adb/gpd-fan-curve.perf /dev/gpd-fan-curve.status
