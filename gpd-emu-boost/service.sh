#!/system/bin/sh
# Magisk runs this at boot. It starts the real script and leaves.
MODDIR=${0%/*}
nohup sh "$MODDIR/boost.sh" > /dev/null 2>&1 &
