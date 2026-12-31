# GPD XP Plus, my modules

Three Magisk modules for an old handheld from 2022 that doesn't get updates anymore.

The long story, with all the mistakes, is on [my blog](https://16ms.dev/posts/gpd-xp-plus/06-the-modules-one-by-one/).

- `gpd-fan-curve`: the fan follows the temperature
- `gpd-emu-boost`: keeps the big cores fast while a game runs in ARMSX3, the PS3 emulator
- `gpd-keymaster-authfix`: makes the right PIN work on Android 16. Read the warning first

## How to use them

You need root with Magisk, and this console. Build the zip:

```sh
python3 scripts/build.py gpd-fan-curve     # the zip is in dist/
```

Install it from the Magisk app and reboot. To remove it, same app and another reboot.

If the console doesn't boot anymore:

```sh
adb wait-for-device shell magisk --remove-modules
```

The numbers are in `/data/adb/gpd-fan-curve.conf` and `/data/adb/gpd-emu-boost.conf`. Change them and save, no reboot needed.

## Warnings

I only have one console, so these were tested on that one. The risk is yours.

- **PIN fix: it removes a security check.** Wrong PINs are still refused, but I wouldn't put it on a phone with my bank
  on it. Only tried on a second user, not on my own profile. If it goes wrong you're locked out and you have to wipe
  everything, so backup first, and start from a spare user. Android 16 on GPD's V1.07 only.
- **Don't leave the fan off.** The module should turn it on at 85 °C, but I've never seen that work, and once I reached 117 °C.
- **The boost makes the console hotter.** I also cut a piece of mine out of it for this repo, and this exact version
  hasn't been on the console yet.

## Thanks

[Magisk](https://github.com/topjohnwu/Magisk) by topjohnwu (the scripts in `META-INF` are theirs) and ARMSX3, the emulator.
Claude helped too. GPL-3.0.
