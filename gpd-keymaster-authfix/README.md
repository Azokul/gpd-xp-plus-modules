# PIN fix

On Android 16, GPD's old key store refuses the PIN even when it's the right one. I wiped this console six times in one day,
mostly because of this.

This module makes the key store accept it.

**It removes a security check.** Android makes the same check just before, so a wrong PIN is still refused. I only tried
it on a second user, also after a reboot. Do the same, and keep a backup.

How: it takes the library from your own console, checks that it's the one from V1.07, changes 8 bytes in a copy, and
checks again. If something doesn't match, it installs nothing. At every boot it puts the copy on top of the original and
restarts the key stores. GPD's file isn't touched.

To remove it: **first your PIN**, then the module, then reboot.

To see if it's working: `cat /dev/gpd-keymaster-authfix.status`
