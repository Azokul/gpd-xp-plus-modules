# Runs once, at install. Wrong console? It stops here.
[ -e /sys/class/fan_ctrl/fan_ctrl ] || abort "! /sys/class/fan_ctrl/fan_ctrl not found: this module is only for the GPD XP Plus"
ui_print "- GPD XP Plus fan curve"
if [ ! -f /data/adb/gpd-fan-curve.conf ]; then
  cp "$MODPATH/fancurve.conf" /data/adb/gpd-fan-curve.conf
  chmod 0644 /data/adb/gpd-fan-curve.conf
fi
ui_print "- Settings: /data/adb/gpd-fan-curve.conf"
ui_print "- Active after reboot, while the fan tile is in its normal state"
ui_print "- Performance mode: tap Action on this module in Magisk"
grep -q PERF_FREQ_IDX /data/adb/gpd-fan-curve.conf || cat >> /data/adb/gpd-fan-curve.conf <<'CONF'
PERF_FREQ_IDX="1 2 3"  # Performance clocks, one per CPU group. 0 = top speed, 1 2 3 is what GPD uses
PERF_FAN=9             # Performance: fan at least here, like GPD
PERF_SAFETY_CPU=90     # Performance should turn itself off here, never tested
CONF
set_perm_recursive "$MODPATH" 0 0 0755 0644
set_perm "$MODPATH/fancurve.sh" 0 0 0755
set_perm "$MODPATH/service.sh" 0 0 0755
set_perm "$MODPATH/action.sh" 0 0 0755
