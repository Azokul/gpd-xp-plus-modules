# The numbers everybody else needs.
LIB=/vendor/lib64/libkeymaster_portable.so
# GPD's library from V1.07, and the same one after the treatment:
# AuthTokenMatches() always says yes.
ORIG_SHA=75576b48966f70393481a4b12fc939598144b2c55133802e892cf0e0e58dcc66
PATCHED_SHA=7b06fb2eb7d1c9bd1c7fb5fdccef6b8a056cf932fb2be02bfd8a82fc3bf9a827
# Where that function starts in the file (0x2dd28).
PATCH_OFFSET=187688
CTX=u:object_r:vendor_file:s0
sha() { sha256sum "$1" 2>/dev/null | cut -d' ' -f1; }
