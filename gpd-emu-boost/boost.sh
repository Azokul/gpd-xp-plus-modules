#!/system/bin/sh
# Keeps the big cores awake while a game runs in ARMSX3.
#
# The emulator works in short bursts. At every pause the big cores slow down, even
# to 659 MHz, and when you move in Persona 5 you feel it. So: game running and
# screen on = minimum clock up. Anything else = minimum clock back to normal.
#
# Don't bother with scaling_min_freq, MediaTek's PPM puts its own number back.
#
# When it gets hot it goes down to "warm" first and lets go only at the end.
# It used to be just on/off.
CONF=/data/adb/gpd-emu-boost.conf
STATUS=/dev/gpd-emu-boost.status
PPM=/proc/ppm/policy/hard_userlimit_min_cpu_freq
tier=off       # off | warm | full
applied=""

say() { /system/bin/log -t gpd-emu-boost "$1" 2>/dev/null; }

game_running() {
  for p in $(pidof "$PKG"); do
    grep -qx "$GAME_THREAD" /proc/$p/task/*/comm 2>/dev/null && return 0
  done
  return 1
}

cpu_temp() {
  for z in /sys/class/thermal/thermal_zone*; do
    [ "$(cat $z/type 2>/dev/null)" = mtktscpu ] && { echo $(( $(cat $z/temp) / 1000 )); return; }
  done
  echo 999   # can't read it? then it's hot, better safe than fried
}

while true; do
  PKG=com.armsx3; GAME_THREAD="rsx::thread"
  MIN_KHZ_C1=2600000; MIN_KHZ_C2=2600000     # full
  WARM_KHZ_C1=2000000; WARM_KHZ_C2=2200000   # warm
  WARM_CPU=86; SAFETY_CPU=92; HYST=3; INTERVAL=3
  [ -f $CONF ] && . $CONF

  t=$(cpu_temp)
  if [ "$(cat /sys/class/leds/lcd-backlight/brightness 2>/dev/null)" = 0 ] || ! game_running; then
    want=off
  else
    # Down right away, up only after it cooled a few degrees (HYST), or it keeps going up and down.
    case $tier in
      full) if [ $t -ge $SAFETY_CPU ]; then want=off; elif [ $t -ge $WARM_CPU ]; then want=warm; else want=full; fi ;;
      warm) if [ $t -ge $SAFETY_CPU ]; then want=off; elif [ $t -lt $((WARM_CPU - HYST)) ]; then want=full; else want=warm; fi ;;
      *)    if [ $t -ge $((SAFETY_CPU - HYST)) ]; then want=off; elif [ $t -ge $WARM_CPU ]; then want=warm; else want=full; fi ;;
    esac
  fi

  case $want in
    full) set="$MIN_KHZ_C1 $MIN_KHZ_C2" ;;
    warm) set="$WARM_KHZ_C1 $WARM_KHZ_C2" ;;
    *)    set="-1 -1" ;;
  esac
  if [ "$set" != "$applied" ]; then
    echo "1 ${set% *}" > $PPM
    echo "2 ${set#* }" > $PPM
    applied=$set
    say "boost $want ($set kHz, cpu ${t}C)"
  fi
  tier=$want
  echo "boost=$tier min=$applied cpu=${t}C" > $STATUS
  sleep $INTERVAL
done
