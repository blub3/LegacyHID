#!/bin/sh
# Cube-specific installer for the tested build. Run as root on Jaguar 6C115.
set -eu
PATH=/bin:/sbin:/usr/bin:/usr/sbin
export PATH LC_ALL=C
LC_ALL=C

fail()
{
    printf '%s\n' "$*" >&2
    exit 1
}

check_md5()
{
    test "$(md5 -q "$1")" = "$2" || fail "Checksum mismatch: $1"
}

[ "$(id -u)" = 0 ] || fail 'Run this installer with sudo.'
[ "$#" = 0 ] || fail 'Place the installer beside the verified KEXT and run without arguments.'
mounts=$(mount)
printf '%s\n' "$mounts" | grep -q '^/dev/disk0s13 on / (' || fail 'Jaguar target partition is not the startup volume.'
printf '%s\n' "$mounts" | grep -q '^/dev/disk1s16 on /Volumes/Backups (' || fail 'Backups partition is unavailable.'
build=$(sw_vers | awk '$1 == "BuildVersion:" { print $2 }')
[ "$build" = 6C115 ] || fail "Expected Jaguar build 6C115, found $build."

extensions=/System/Library/Extensions
destination="$extensions/Flow2Keyboard.kext"
bundle_id=org.legacyhid.Flow2Keyboard
[ ! -e "$destination" ] && [ ! -L "$destination" ] || fail 'The destination already exists.'
usb=$(ioreg -p IOUSB -w 0)
if printf '%s\n' "$usb" | grep -qi 'Flow2@Lofree'; then
    fail 'Unplug the Flow 2 before installation.'
fi
printf '%s\n' "$usb" | grep -q 'Apple Keyboard' || fail 'Connect the Apple keyboard before installation.'
modules=$(kextstat)
if printf '%s\n' "$modules" | grep -Fq "$bundle_id"; then
    fail 'A LegacyHID module is already loaded.'
fi
for required in 'com.apple.iokit.IOHIDFamily (1.2)' 'com.apple.iokit.IOHIDSystem (1.2)' 'com.apple.iokit.IOUSBFamily (1.9)'; do
    printf '%s\n' "$modules" | grep -Fq "$required" || fail "Expected loaded dependency: $required"
done

backup=/Volumes/Backups/LegacyHID-6C115-20261129.iuP9Yc/jaguar-cache-backup.tar
check_md5 "$backup" 164fef38d6cf9107d9e8e71848eb9565
check_md5 /System/Library/Extensions.mkext aa5570deb2971038b1a5ce807efe57cb
check_md5 /System/Library/Extensions.kextcache 16a753f8e774584be8f9f3785410dbe7

source=$(dirname "$0")/Flow2Keyboard.kext/Contents
binary_md5=e98a441d22e4db2a4baa9b215cafceac
plist_md5=1e6a6bf4aa69afc6f8477f73cd845923
check_md5 "$source/MacOS/Flow2Keyboard" "$binary_md5"
check_md5 "$source/Info.plist" "$plist_md5"

umask 022
stage=$(mktemp -d /private/var/tmp/LegacyHID-install.XXXXXX)
chmod 755 "$stage"
bundle="$stage/Flow2Keyboard.kext"
mkdir -m 755 "$bundle" "$bundle/Contents" "$bundle/Contents/MacOS"
cat "$source/MacOS/Flow2Keyboard" > "$bundle/Contents/MacOS/Flow2Keyboard"
cat "$source/Info.plist" > "$bundle/Contents/Info.plist"
chmod 755 "$bundle/Contents/MacOS/Flow2Keyboard"
chmod 644 "$bundle/Contents/Info.plist"
chown -R root:wheel "$stage"
check_md5 "$bundle/Contents/MacOS/Flow2Keyboard" "$binary_md5"
check_md5 "$bundle/Contents/Info.plist" "$plist_md5"
/sbin/kextload -n -t "$bundle"

[ ! -e "$destination" ] && [ ! -L "$destination" ] || fail 'The destination appeared during staging.'
mv "$bundle" "$destination"
if ! touch "$extensions"; then
    mv "$destination" "$bundle"
    fail 'Cache invalidation failed. The bundle was moved back to staging.'
fi
check_md5 "$destination/Contents/MacOS/Flow2Keyboard" "$binary_md5"
check_md5 "$destination/Contents/Info.plist" "$plist_md5"
ls -ld "$destination" "$destination/Contents/Info.plist" "$destination/Contents/MacOS/Flow2Keyboard"
sync
printf '%s\n' 'LegacyHID installed on Jaguar. Leave the Flow 2 unplugged and wait for restart instructions.'
