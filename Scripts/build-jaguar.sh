#!/bin/sh
# Run with the staged Jaguar Apple source trees on the Power Mac G5.
set -eu
hid=$1
out=$2
xnu=${XNUROOT:-xnu-xnu-344}
sdk=${SDKROOT:-/Developer/SDKs/MacOSX10.3.9.sdk}
kernel="$sdk/System/Library/Frameworks/Kernel.framework/Headers"
src=Sources/Jaguar
bundle="$out/Flow2Keyboard.kext"
mkdir -p "$bundle/Contents/MacOS"
cp "$src/Info.plist" "$bundle/Contents/Info.plist"

cc=/usr/bin/gcc-3.3
if [ "${LEGACYHID_DEBUG:-0}" = 1 ]; then
    set -- -DLEGACYHID_DEBUG
else
    set --
fi
"$cc" -x c++ -c -Wall -W -O2 -arch ppc -mcpu=750 -mno-altivec \
    -static -fapple-kext -mno-long-branch -fno-rtti -fno-exceptions -fno-common -nostdinc \
    -DKERNEL -DKERNEL_PRIVATE -DAPPLE -D__APPLE_API_PRIVATE \
    -I"$xnu/iokit" -I"$xnu/libkern" -I"$xnu/pexpert" -I"$hid/IOHIDFamily" -I"$hid/IOHIDSystem" -I"$kernel" -I"$kernel/bsd" \
    "$@" "$src/Flow2Keyboard.cpp" -o "$out/Flow2Keyboard.o"
for source in "$src/Module.c" "$xnu/libkern/kmod/cplus_start.c" "$xnu/libkern/kmod/cplus_stop.c"; do
    object=${source##*/}
    "$cc" -c -O2 -arch ppc -mcpu=750 -mno-altivec -static -fno-common \
        -mno-long-branch -nostdinc -DKERNEL -I"$kernel" -I"$kernel/bsd" \
        "$source" -o "$out/${object%.c}.o"
done
/usr/bin/ld -arch ppc -r -o "$bundle/Contents/MacOS/Flow2Keyboard" \
    "$out/Flow2Keyboard.o" "$out/Module.o" "$out/cplus_start.o" "$out/cplus_stop.o"
chmod 755 "$bundle" "$bundle/Contents" "$bundle/Contents/MacOS" "$bundle/Contents/MacOS/Flow2Keyboard"
chmod 644 "$bundle/Contents/Info.plist"
/usr/bin/file "$bundle/Contents/MacOS/Flow2Keyboard"
/usr/bin/otool -hv "$bundle/Contents/MacOS/Flow2Keyboard"
/usr/bin/nm -u "$bundle/Contents/MacOS/Flow2Keyboard"
