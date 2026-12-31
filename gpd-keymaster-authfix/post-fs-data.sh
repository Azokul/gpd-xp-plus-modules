#!/system/bin/sh
# Right PIN, and GPD's key store still says no. So:
# put the patched copy on top of GPD's library (the original stays there, untouched),
# then restart the two key stores. They start before Magisk, so by now they have
# already loaded the old one.
MODDIR=${0%/*}
. "$MODDIR/common.sh"
STATUS=/dev/gpd-keymaster-authfix.status
log_s() { echo "$(date +%T) $*" >> "$STATUS"; log -t gpd-km-authfix "$*"; }

if [ "$(sha "$LIB")" != "$ORIG_SHA" ]; then
  log_s "skip: vendor library changed, not patching"; exit 0
fi
if [ "$(sha "$MODDIR/libkeymaster_portable.so")" != "$PATCHED_SHA" ]; then
  log_s "skip: patched copy missing or changed"; exit 0
fi
chcon "$CTX" "$MODDIR/libkeymaster_portable.so"
mount -o bind "$MODDIR/libkeymaster_portable.so" "$LIB" || { log_s "bind mount failed"; exit 0; }

old=$(pidof android.hardware.keymaster@4.0-service)
setprop ctl.restart vendor.keymaster-4-0
i=0
while [ $i -lt 50 ]; do
  new=$(pidof android.hardware.keymaster@4.0-service)
  [ -n "$new" ] && [ "$new" != "$old" ] && break
  sleep 0.1; i=$((i + 1))
done
setprop ctl.restart keystore2
log_s "active: keymaster pid $old -> ${new:-?}, keystore2 restarted"
