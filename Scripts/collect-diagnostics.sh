#!/bin/sh
# Run locally on the vintage Mac, or stream over SSH. Output can contain identifiers.
set -u
PATH=/bin:/sbin:/usr/bin:/usr/sbin
export PATH
LC_ALL=C
export LC_ALL

section()
{
    printf '\n--- %s ---\n' "$1"
    shift
    "$@" 2>&1
    status=$?
    if [ "$status" -ne 0 ]; then
        printf '[exit status %s]\n' "$status"
    fi
}

os_info=$(sw_vers) || exit 1
version=$(printf '%s\n' "$os_info" | awk '$1 == "ProductVersion:" { print $2 }')
case "$version" in
    10.1|10.1.*|10.2|10.2.*|10.3|10.3.*|10.4|10.4.*|10.5|10.5.*) ;;
    *) printf 'Unsupported capture host: %s\n' "$version" >&2; exit 1 ;;
esac

section 'Operating system and build' sw_vers
section 'Capture time UTC' date -u
section 'Darwin version' uname -r
section 'Kernel build' uname -v
section 'Architecture' uname -m
section 'Machine model' sysctl hw.model
section 'Free space on startup volume' df -k /
for tool in /usr/bin/gcc /usr/bin/gcc-[0-9]* /usr/bin/g++-[0-9]* /usr/bin/xcodebuild /usr/bin/pbxbuild /usr/bin/ld /usr/bin/otool /usr/bin/nm /usr/bin/make; do
    [ -x "$tool" ] && ls -l "$tool"
done
for cc in /usr/bin/gcc /usr/bin/gcc-[0-9]* /usr/bin/g++-[0-9]*; do
    [ -x "$cc" ] && section "$cc" "$cc" --version
done
[ ! -x /usr/bin/xcodebuild ] || section 'Xcode version' /usr/bin/xcodebuild -version
for path in /Developer/SDKs/* /Developer/Applications/Xcode.app /Developer/Applications/Project\ Builder.app /Developer/Applications/Utilities/*USB* /Developer/Applications/Utilities/*/*USB* /System/Library/Frameworks/Kernel.framework/Headers /System/Library/Frameworks/IOKit.framework/Headers; do
    [ -e "$path" ] && ls -ld "$path"
done
if command -v kextstat >/dev/null 2>&1; then
    section 'Loaded kernel extensions and dependency indices' kextstat
elif command -v kmodstat >/dev/null 2>&1; then
    section 'Loaded kernel modules (may require root)' kmodstat
fi
for bundle in /System/Library/Extensions/IOUSBFamily.kext /System/Library/Extensions/IOHIDFamily.kext /System/Library/Extensions/AppleUSBKeyboard.kext /System/Library/Extensions/IOUSBFamily.kext/Contents/PlugIns/AppleUSBKeyboard.kext /System/Library/Extensions/IOUSBFamily.kext/Contents/PlugIns/*HID*.kext /System/Library/Extensions/IOUSBFamily.kext/Contents/PlugIns/*Composite*.kext; do
    for info in "$bundle/Contents/Info.plist" "$bundle/Info.plist"; do
        [ -f "$info" ] || continue
        section "$info" cat "$info"
    done
done
section 'USB plane' ioreg -p IOUSB -l -w 0
section 'I/O Service plane' ioreg -p IOService -l -w 0
for log in /var/log/system.log /var/log/kernel.log; do
    if [ -r "$log" ]; then
        printf '\n--- Recent USB/HID messages in %s ---\n' "$log"
        tail -n 1000 "$log" | grep -Ei 'Flow2|IOUSB|IOHID|USBProber|report descriptor|endpoint|overcurrent|not enough power'
    fi
done
exit 0
