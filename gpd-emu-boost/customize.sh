# Runs once, at install. Wrong console? It stops here.
[ -e /proc/ppm/policy/hard_userlimit_min_cpu_freq ] || abort "! MediaTek PPM not found: this module is only for the GPD XP Plus"
ui_print "- GPD XP Plus emulator CPU boost"
[ -f /data/adb/gpd-emu-boost.conf ] || { cp "$MODPATH/boost.conf" /data/adb/gpd-emu-boost.conf; chmod 0644 /data/adb/gpd-emu-boost.conf; }
ui_print "- Settings: /data/adb/gpd-emu-boost.conf; state: cat /dev/gpd-emu-boost.status"
ui_print "- Active after reboot"
set_perm_recursive "$MODPATH" 0 0 0755 0644
set_perm "$MODPATH/boost.sh" 0 0 0755
set_perm "$MODPATH/service.sh" 0 0 0755
