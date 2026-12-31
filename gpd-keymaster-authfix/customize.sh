# Runs once, at install. Takes the library from YOUR console, changes 8 bytes in a
# copy, and checks everything twice. One byte off and it installs nothing.
. "$MODPATH/common.sh"
ui_print "- GPD XP Plus screen-lock fix (keymaster)"
[ -f "$LIB" ] || abort "! $LIB not found"
[ "$(sha "$LIB")" = "$ORIG_SHA" ] || abort "! $LIB is not the stock V1.07 file this patch was tested on; nothing installed"
cp "$LIB" "$MODPATH/libkeymaster_portable.so" || abort "! copy failed"
# mov w0, #1 ; ret = "yes, and go back". In octal, so any printf gets it.
printf '\040\000\200\122\300\003\137\326' | dd of="$MODPATH/libkeymaster_portable.so" bs=1 seek="$PATCH_OFFSET" conv=notrunc 2>/dev/null
[ "$(sha "$MODPATH/libkeymaster_portable.so")" = "$PATCHED_SHA" ] || abort "! patched file has an unexpected SHA-256; nothing installed"
set_perm_recursive "$MODPATH" 0 0 0755 0644
set_perm "$MODPATH/libkeymaster_portable.so" 0 0 0644 "$CTX"
set_perm "$MODPATH/post-fs-data.sh" 0 0 0755
ui_print "- Patched copy verified. Active after reboot."
ui_print "- Test a PIN on a spare user before setting one on your own."
