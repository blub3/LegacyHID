#!/bin/sh
# Run on the G5 with a private extraction of the December 2001 Developer Tools.
set -eu
tools=$1
hid=$2
out=$3
kernel="$tools/System/Library/Frameworks/Kernel.framework/Versions/A/Headers"
exec_prefix="$tools/usr/libexec/gcc/darwin/ppc"
bundle="$out/Flow2Keyboard.kext"
mkdir -p "$bundle/Contents/MacOS"
cp Sources/Puma/Info.plist "$bundle/Contents/Info.plist"

# IOHIDFamily 8.3 uses array indices where 33 exposes range indices.
sed -e 's/JaguarElementFields/PumaElementFields/g' \
    -e 's/Jaguar exposes/Puma exposes/' \
    -e 's/getRangeIndex()/getArrayIndex()/g; s/:::/: : :/g' \
    Sources/Jaguar/Flow2Keyboard.cpp > "$out/Flow2KeyboardPuma.cpp"

"$tools/usr/bin/cc" -B"$exec_prefix/2.95.2/" -B"$exec_prefix/" \
    -x c++ -c -Wall -W -O2 -mcpu=750 -static -mlong-branch \
    -fno-rtti -fno-exceptions -fno-common -nostdinc \
    -DKERNEL -DKERNEL_PRIVATE -DAPPLE -D__APPLE_API_PRIVATE \
    -I"$hid/IOHIDFamily" -I"$kernel" -I"$kernel/bsd" \
    -I"$out" -ISources/Jaguar \
    Sources/Puma/Extension.cpp -o "$bundle/Contents/MacOS/Flow2Keyboard"
chmod 755 "$bundle" "$bundle/Contents" "$bundle/Contents/MacOS" "$bundle/Contents/MacOS/Flow2Keyboard"
chmod 644 "$bundle/Contents/Info.plist"
file "$bundle/Contents/MacOS/Flow2Keyboard"
otool -hv "$bundle/Contents/MacOS/Flow2Keyboard"
nm -u "$bundle/Contents/MacOS/Flow2Keyboard"
