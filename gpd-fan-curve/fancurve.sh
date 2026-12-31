#!/system/bin/sh
# The fan follows the temperature.
#
# The fan is a file, /sys/class/fan_ctrl/fan_ctrl, and you write a level in it:
#   0-2   off, all three
#   3-10  on, level x 10 %
#
# GPD's fan tile writes there too, and keeps its state in the global setting
# set_quick_settings_chip_fan: 0 = off, 1 = normal (level 6), 2 = high (8-9).
# With the tile on normal the curve is in charge. Off and high are left to GPD.
#
# With the tile off it should turn the fan on at OFF_SAFETY_CPU. I've never seen
# it work, and I did reach 117 degrees once, so don't leave the fan off.
#
# Performance mode does what GPD's tile does (a GSI doesn't have it): clocks held at
# 1.8 / 2.35 / 2.6 GHz through PPM and fan at PERF_FAN or more. It's on while
# /data/adb/gpd-fan-curve.perf exists. A reboot turns it off.
#
# To play with it:
#   --dry-run  says what it would do, doesn't touch the fan
#   --for=N    stops after N seconds
#   --no-wait  doesn't wait for the boot to finish
#   --conf=F   reads the settings from F

MODDIR=${0%/*}
CONF=/data/adb/gpd-fan-curve.conf
FAN=/sys/class/fan_ctrl/fan_ctrl
STATUS=/dev/gpd-fan-curve.status
PERF_FLAG=/data/adb/gpd-fan-curve.perf
PPM=/proc/ppm/policy/ut_fix_freq_idx
SETTINGS_XML=/data/system/users/0/settings_global.xml

DRY=0; FOR=0; WAIT=1
for a in "$@"; do
  case "$a" in
    --dry-run) DRY=1 ;;
    --for=*) FOR=${a#--for=} ;;
    --no-wait) WAIT=0 ;;
    --conf=*) CONF=${a#--conf=} ;;
  esac
done

# Just the defaults. Yours are in /data/adb/gpd-fan-curve.conf, read again at every round.
POLL=2                 # seconds between a look and the next
DOWN_HOLD=15           # seconds to wait before slowing down one step
REFRESH=10             # write the level again every now and then, in case GPD's tile changed it
MIN_LEVEL=3            # never below 30 % (put 0 if you want it to stop when cool)
CPU_STEPS="50:4 58:5 64:6 70:7 75:8 79:9 83:10"   # "degrees:level", CPU
BOARD_STEPS="40:6 44:8 48:10"                     # "degrees:level", board, next to the chip
OFF_SAFETY_CPU=85      # tile off: should turn on from here...
OFF_SAFETY_EXIT=75     # ...and off again below this
CURVE_TILE_STATE=1     # 1 = tile on normal
PERF_FREQ_IDX="1 2 3"  # Performance clocks, one per CPU group. 0 = top speed
PERF_FAN=9             # Performance: fan at least here, like GPD
PERF_SAFETY_CPU=90     # Performance should turn itself off here, never tested

zone_by_type() {
  for z in /sys/class/thermal/thermal_zone*; do
    [ "$(cat "$z/type" 2>/dev/null)" = "$1" ] && { echo "$z/temp"; return; }
  done
}
CPU_T=$(zone_by_type mtktscpu)
BOARD_T=$(zone_by_type mtktsAP)

say() {
  log -t gpd-fan "$*" 2>/dev/null
  [ "$DRY" = 1 ] && echo "$*"
}

valid_temp() {  # in thousandths of a degree. Over 150 is a broken sensor
  case "$1" in ''|*[!0-9]*) return 1 ;; esac
  [ "$1" -le 150000 ]
}

level_for() {  # temperature, steps, lowest level
  t=$(( $1 / 1000 )); l=$3
  for s in $2; do
    th=${s%%:*}; lv=${s##*:}
    [ "$t" -ge "$th" ] && [ "$lv" -gt "$l" ] && l=$lv
  done
  echo "$l"
}

tile_state() {
  v=$(grep 'name="set_quick_settings_chip_fan"' "$SETTINGS_XML" 2>/dev/null | sed -n 's/.* value="\([0-9]*\)".*/\1/p' | head -n 1)
  [ -n "$v" ] || v=$(settings get global set_quick_settings_chip_fan 2>/dev/null)
  case "$v" in ''|*[!0-9]*) v=1 ;; esac
  echo "$v"
}

write_fan() {
  [ "$DRY" = 1 ] || echo "$1" > "$FAN"
}

ppm_pinned() {  # are the clocks still held? GPD's app checks it the same way
  want=""; i=0
  for x in $PERF_FREQ_IDX; do want="${want}cluster $i fix freq idx = $x "; i=$((i + 1)); done
  [ "$(tr '\n' ' ' < "$PPM" 2>/dev/null)" = "$want" ]
}

write_ppm() {
  [ "$DRY" = 1 ] || echo "$1" > "$PPM"
}

if [ "$WAIT" = 1 ] && [ "$DRY" = 0 ]; then
  until [ "$(getprop sys.boot_completed)" = 1 ]; do sleep 5; done
  sleep 20   # let GPD's tile set its level first
fi

say "start: cpu sensor ${CPU_T:-missing}, board sensor ${BOARD_T:-missing}, dry-run $DRY"

cur=-1        # last level written, -1 = the tile is in charge
perf=0        # 1 = Performance is on
if [ "$DRY" = 0 ]; then
  rm -f "$PERF_FLAG"                       # new boot, no Performance
  ppm_pinned && write_ppm "-1 -1 -1"
fi
below=0       # how long it has been cool enough to slow down
since_write=0
safety=0
elapsed=0

while :; do
  [ -f "$CONF" ] && . "$CONF"
  ct=$(cat "$CPU_T" 2>/dev/null); bt=$(cat "$BOARD_T" 2>/dev/null)
  st=$(tile_state)

  if valid_temp "$ct" && valid_temp "$bt"; then
    a=$(level_for "$ct" "$CPU_STEPS" "$MIN_LEVEL")
    b=$(level_for "$bt" "$BOARD_STEPS" "$MIN_LEVEL")
    target=$(( a > b ? a : b ))
    temps="cpu=$(( ct / 1000 )) board=$(( bt / 1000 ))"
    sensors=ok
  else
    target=10; temps="cpu=$ct board=$bt"; sensors=failed
  fi

  if [ "$st" = 0 ] && [ "$sensors" = ok ]; then
    c=$(( ct / 1000 ))
    if [ "$safety" = 0 ] && [ "$c" -ge "$OFF_SAFETY_CPU" ]; then safety=1; say "tile off but cpu ${c}C: fan on (safety)"; fi
    if [ "$safety" = 1 ] && [ "$c" -lt "$OFF_SAFETY_EXIT" ]; then safety=0; say "cpu ${c}C: safety over, fan back to tile (off)"; write_fan 0; cur=-1; fi
  else
    safety=0
  fi

  # Performance: hold the clocks, fan at PERF_FAN or more.
  if [ -f "$PERF_FLAG" ]; then
    if [ "$sensors" = ok ] && [ $(( ct / 1000 )) -ge "$PERF_SAFETY_CPU" ]; then
      rm -f "$PERF_FLAG"; say "performance off: cpu $(( ct / 1000 ))C >= $PERF_SAFETY_CPU (safety)"
    else
      [ "$perf" = 0 ] && say "performance on: ppm '$PERF_FREQ_IDX', fan >= $PERF_FAN"
      perf=1
      ppm_pinned || write_ppm "$PERF_FREQ_IDX"
      [ "$target" -lt "$PERF_FAN" ] && target=$PERF_FAN
    fi
  fi
  if [ "$perf" = 1 ] && [ ! -f "$PERF_FLAG" ]; then
    write_ppm "-1 -1 -1"; perf=0; say "performance off: clocks released, fan back to the curve"
  fi

  if [ "$perf" = 1 ] || [ "$st" = "$CURVE_TILE_STATE" ] || [ "$sensors" = failed ] || [ "$safety" = 1 ]; then
    new=$cur
    if [ "$target" -gt "$cur" ]; then
      new=$target; below=0
    elif [ "$target" -lt "$cur" ]; then
      below=$(( below + POLL ))
      if [ "$below" -ge "$DOWN_HOLD" ]; then new=$(( cur - 1 )); below=0; fi
    else
      below=0
    fi
    if [ "$new" != "$cur" ]; then
      write_fan "$new"; say "level $cur -> $new ($temps, tile $st, sensors $sensors)"
      cur=$new; since_write=0
    elif [ "$since_write" -ge "$REFRESH" ]; then
      write_fan "$cur"; since_write=0
    fi
    mode=curve; [ "$perf" = 1 ] && mode=performance
  else
    [ "$cur" != -1 ] && say "tile state $st: leaving the fan to GPD's tile"
    cur=-1; below=0; mode=tile
  fi

  echo "$(date +%T) mode=$mode tile=$st $temps target=$target level=$cur" > "$STATUS" 2>/dev/null
  [ "$DRY" = 1 ] && echo "$(date +%T) mode=$mode tile=$st $temps target=$target level=$cur"

  sleep "$POLL"
  elapsed=$(( elapsed + POLL )); since_write=$(( since_write + POLL ))
  [ "$FOR" -gt 0 ] && [ "$elapsed" -ge "$FOR" ] && break
done
[ "$perf" = 1 ] && write_ppm "-1 -1 -1"
say "stop"
