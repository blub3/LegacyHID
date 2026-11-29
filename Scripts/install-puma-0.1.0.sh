#!/bin/sh
# Cube-specific installer for the tested Puma build.
set -eu
PATH=/bin:/sbin:/usr/bin:/usr/sbin
LC_ALL=C
export PATH LC_ALL

fail()
{
    printf '%s\n' "$*" >&2
    exit 1
}

check_md5()
{
    test "$(openssl dgst -md5 < "$1")" = "$2" || fail "Checksum mismatch: $1"
}

[ "$(id -u)" = 0 ] || fail 'Run with sudo.'
[ "$#" = 0 ] || fail 'Run without arguments beside the verified KEXT.'
mounts=$(mount)
printf '%s\n' "$mounts" | grep -q '^/dev/disk0s12 on / (' || fail 'Puma is not the startup volume.'
printf '%s\n' "$mounts" | grep -q '^/dev/disk1s16 on /Volumes/Backups (' || fail 'Backups partition is unavailable.'
build=$(sw_vers | awk '$1 == "BuildVersion:" {print $2}')
[ "$build" = 5G64 ] || fail "Expected Puma build 5G64, found $build."

extensions=/System/Library/Extensions
destination="$extensions/Flow2Keyboard.kext"
[ ! -e "$destination" ] && [ ! -L "$destination" ] || fail 'The destination already exists.'
usb=$(ioreg -p IOUSB -w 0)
if printf '%s\n' "$usb" | grep -qi 'Flow2@Lofree'; then
    fail 'Unplug the Flow 2 before installation.'
fi
printf '%s\n' "$usb" | grep -q 'Apple Keyboard' || fail 'Connect the Apple keyboard before installation.'
modules=$(/usr/sbin/kmodstat)
if printf '%s\n' "$modules" | grep -Fq 'org.legacyhid.Flow2KeyboardPuma'; then
    fail 'A LegacyHID Puma module is already loaded.'
fi
for required in 'com.apple.iokit.IOHIDFamily (1.1)' 'com.apple.iokit.IOHIDSystem (1.1)' 'com.apple.iokit.IOUSBFamily (1.8.4)'; do
    printf '%s\n' "$modules" | grep -Fq "$required" || fail "Expected loaded dependency: $required"
done

backup=/Volumes/Backups/LegacyHID-Puma-5G64-20261129-222723-878/puma-cache-backup.tar
cache=/System/Library/Extensions.mkext
check_md5 "$backup" 7ce7ec991bf807d6f1d79e025f7e0d41
check_md5 "$cache" 8b0b2f66312b183555ede4fa56244336

source=$(dirname "$0")/Flow2Keyboard.kext/Contents
binary_md5=4580816603158ac23b836c4ddb034ace
plist_md5=5e396548f4671d9902185b805582ea49
check_md5 "$source/MacOS/Flow2Keyboard" "$binary_md5"
check_md5 "$source/Info.plist" "$plist_md5"

umask 022
stage=/private/var/tmp/LegacyHID-Puma-install.$$
mkdir -m 755 "$stage"
bundle="$stage/Flow2Keyboard.kext"
mkdir -m 755 "$bundle" "$bundle/Contents" "$bundle/Contents/MacOS"
cat "$source/MacOS/Flow2Keyboard" > "$bundle/Contents/MacOS/Flow2Keyboard"
cat "$source/Info.plist" > "$bundle/Contents/Info.plist"
chmod 755 "$bundle/Contents/MacOS/Flow2Keyboard"
chmod 644 "$bundle/Contents/Info.plist"
chown -R root:wheel "$stage"
check_md5 "$bundle/Contents/MacOS/Flow2Keyboard" "$binary_md5"
check_md5 "$bundle/Contents/Info.plist" "$plist_md5"

[ ! -e "$destination" ] && [ ! -L "$destination" ] || fail 'The destination appeared during staging.'
mv "$bundle" "$destination"
if ! touch "$extensions" || [ ! "$extensions" -nt "$cache" ]; then
    mv "$destination" "$bundle"
    fail 'Cache invalidation failed. The bundle was moved back to staging.'
fi
check_md5 "$destination/Contents/MacOS/Flow2Keyboard" "$binary_md5"
check_md5 "$destination/Contents/Info.plist" "$plist_md5"
ls -ld "$destination" "$destination/Contents/Info.plist" "$destination/Contents/MacOS/Flow2Keyboard"
sync
printf '%s\n' 'LegacyHID Puma 0.1.0 installed. Leave the Flow 2 unplugged and wait for restart instructions.'
