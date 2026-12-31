# Fan curve

GPD's fan has three positions and stays there, no matter how hot the chip gets. This one looks at the temperature.

| CPU °C | below 50 | 50 | 58 | 64 | 70 | 75 | 79 | 83 |
|---|---|---|---|---|---|---|---|---|
| Fan | 30 % | 40 % | 50 % | 60 % | 70 % | 80 % | 90 % | 100 % |

The board has its own curve (60 % from 40 °C, 80 % from 44, 100 % from 48) and the higher one wins. It goes up at once and
comes down one step every 15 seconds. If a sensor can't be read, it goes to 100 %. The battery sensor always says 25 °C, so I ignore it.

It works with GPD's fan tile on normal. LineageOS doesn't have the tile, so there it's always on.

**Don't leave the fan off.** It should turn on at 85 °C by itself. I've never seen that work, and once the CPU got to 117 °C and the console rebooted.

The Action button in Magisk is GPD's Performance mode: same clocks, fan at 90 % or more.

```sh
cat /dev/gpd-fan-curve.status                    # what it's doing now
sh fancurve.sh --dry-run --no-wait --for=60      # as root, a test that doesn't touch the fan
```
