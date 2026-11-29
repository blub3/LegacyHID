# Permanent LegacyHID Puma 0.1.0 installation

**Status: installed. First boot, automatic attachment and basic typing passed.** The Cube runs Puma 10.1 build 5G64 from `/dev/disk0s12`, volume **Mac OS X 10.1**. The temporary load ended during the Tiger recovery rehearsal. The permanent destination is `/System/Library/Extensions/Flow2Keyboard.kext`. Jaguar is on disk0s13 and is outside this procedure.

Use the tested PPC build, bundle ID `org.legacyhid.Flow2KeyboardPuma`. The file MD5s are:

| File | MD5 |
| --- | --- |
| Contents/MacOS/Flow2Keyboard | `4580816603158ac23b836c4ddb034ace` |
| Contents/Info.plist | `5e396548f4671d9902185b805582ea49` |

Puma's observed extension cache is `/System/Library/Extensions.mkext` with MD5 `8b0b2f66312b183555ede4fa56244336`. No Extensions.kextcache or kernel cache directory was present. Puma supplies `/usr/sbin/mkextcache`; BootX scans Extensions if the archive is absent or older than the directory, and Puma's startup script rebuilds a missing or stale archive. [BootX-36](https://github.com/apple-oss-distributions/BootX/blob/BootX-36/bootx.tproj/sl.subproj/drivers.c#L167) · [Startup-78](https://github.com/apple-oss-distributions/Startup/blob/Startup-78/init-rc/rc#L135).

## Before installation

1. With permission to restart, use the Apple keyboard and Startup Manager (hold Option at startup) to boot **Mac OS X 10.4**. Tiger 10.4.11 build 8S165 is on disk0s11 and previously booted on this Cube. Confirm from Tiger that it mounts Puma disk0s12 read/write. Verify by writing, reading and removing a disposable file under Puma's `private/var/tmp`. Confirm Tiger can read the separate HFS+ **Backups** volume on disk1s16. Keep this procedure available off the Cube. [Apple Startup Manager instructions](https://support.apple.com/en-ca/guide/mac-help/mchlp1034/mac).
2. In Puma, capture the live Extensions directory metadata and archive the original Extensions.mkext to a dated folder on **Backups**. Preserve archive entry ownership, mode and timestamp. Extract a verification copy into a scratch directory and compare it byte for byte against the live cache. Record the cache and archive hashes, and keep a private workstation copy. If cache state has changed since inspection, back up the current file before continuing. The backup is recorded below.
3. Return to Puma with the Flow 2 unplugged and the Apple keyboard connected. Verify running build 5G64 and startup partition disk0s12, the empty destination, matching bundle checksums, and the expected stock HID and USB versions. Run privileged `/usr/sbin/kmodstat` to confirm the temporary module is unloaded. Stop if these checks fail.

## Installation after approval

1. Copy the verified two-file bundle into a fresh root-owned staging directory on Puma. Set root:wheel ownership, mode 0755 on directories and the executable, and mode 0644 on the plist. Recheck checksums using `openssl dgst -md5 < file`. The existing Puma `kmodsyms` no-load report validates the candidate; Puma's `kextload` has no no-load option.
2. Move the staged bundle into the previously absent destination. Verify installed checksums and metadata. Touch Puma's Extensions directory and verify it is newer than Extensions.mkext. Keep the cache backup. Apple extensions and both other startup volumes are outside the write scope.
3. After an approved restart into Puma with the Flow 2 unplugged, verify boot, SSH and the Apple keyboard. Verify the installed bundle and the I/O catalogue. Reconnect the Flow 2 on the same port and observe whether Puma automatically attaches LegacyHID to interface 2. Confirm `asd` in TextEdit before calling the permanent installation functional. If the attached module unloads after unplug, test automatic reload from the installed bundle after a longer disconnect.

## Rollback if Puma cannot boot

Power the Cube off if frozen, unplug the Flow 2 and keep the Apple keyboard connected. Hold Option during startup and choose **Mac OS X 10.4**. From Tiger, use `mount` to identify **Mac OS X 10.1**, expected on disk0s12. Verify the volume is mounted read/write and its SystemVersion.plist reports 5G64. If the volume cannot be mounted, stop before writing to another volume.

On Tiger, the following moves only the added bundle and cache on the verified Puma volume to quarantine. The original cache backup remains on **Backups**.

```sh
sudo /bin/sh <<'ROLLBACK'
set -eu
puma='/Volumes/Mac OS X 10.1'
mount | grep -q '^/dev/disk0s12 on /Volumes/Mac OS X 10.1 ('
library="$puma/System/Library"
extensions="$library/Extensions"
test -d "$extensions"
grep -q '<string>5G64</string>' "$library/CoreServices/SystemVersion.plist"
quarantine=$(mktemp -d "$puma/private/var/tmp/LegacyHID-Puma-rollback.XXXXXX")
if [ -d "$extensions/Flow2Keyboard.kext" ]; then
    mv "$extensions/Flow2Keyboard.kext" "$quarantine/"
fi
if [ -f "$library/Extensions.mkext" ]; then
    mv "$library/Extensions.mkext" "$quarantine/"
fi
touch "$extensions"
test ! -e "$extensions/Flow2Keyboard.kext"
printf 'Quarantine: %s\n' "$quarantine"
ROLLBACK
```

Boot Puma with the Flow 2 unplugged. Puma's BootX can scan the stock Extensions directory and Puma can rebuild its mkext. Confirm the Apple keyboard and SSH work and that privileged kmodstat does not list the Puma LegacyHID bundle ID. If a cache restoration is needed, use the verified pre-install archive for the Puma volume and restore original metadata. Do not run Tiger's cache tool against Puma. Use the same alternate-volume rollback if Puma still boots, so an active keyboard driver need not be unloaded.

## Pre-install backup completed

On 29 November 2026, Puma 5G64 was running from disk0s12. The permanent destination was empty. The original `Extensions.mkext` was archived to `/Volumes/Backups/LegacyHID-Puma-5G64-20261129-222723-878/puma-cache-backup.tar` on disk1s16. The extracted file matched the live cache byte for byte and the archive preserved the original root:wheel ownership, mode and timestamp. A private workstation copy matched the archive MD5 `7ce7ec991bf807d6f1d79e025f7e0d41`. Tiger's live recovery check passed as recorded below. Neither Puma nor Jaguar system extension directories were changed.

## Tiger recovery rehearsal completed

Tiger 10.4.11 build 8S165 booted from disk0s11. SSH confirmed the Puma 5G64 partition disk0s12 was mounted at `/Volumes/Mac OS X 10.1` and Backups was mounted from disk1s16. A disposable file under Puma's `private/var/tmp` was written, read back and removed from Tiger. The Puma cache archive on Backups matched the recorded MD5 and contained the original Extensions.mkext. The permanent Puma destination remained empty. The rehearsal did not execute rollback or write to either system extension directory.

## Permanent bundle verified before restart

On 29 November 2026, SSH verified the installed 0.1.0 bundle on Puma 5G64, disk0s12. The executable and plist matched the tested MD5 digests. Directories and executable were mode 0755, the plist mode 0644, and all bundle entries were root:wheel. The Extensions directory was newer than the unchanged Extensions.mkext, marking it stale. The cache and its off-volume archive still matched their verified digests. The Apple keyboard was present and the Flow 2 was unplugged. Jaguar was outside the install scope.

## First boot after installation

Puma 5G64 booted from disk0s12 with the Flow 2 unplugged. The tester confirmed the Apple keyboard works. After Remote Login was restarted, SSH verified the installed executable and plist still matched 0.1.0, the Apple keyboard was present, and the I/O catalogue contained the LegacyHID Puma personality. The observed Extensions.mkext was zero bytes, so a populated rebuilt cache was not verified. Puma nevertheless booted and registered the installed personality. The demand-load and typing results are recorded below.

With no manual loader run after this boot, the same-port wired reconnect caused kextd to log a load for `org.legacyhid.Flow2KeyboardPuma`. The registry showed Flow2Keyboard beneath IOUSBHIDDriver on interface 2, and the startup log recorded 127 subscriptions. Automatic loading and attachment passed. The tester confirmed the Flow 2 typed `asd` exactly once in TextEdit. Post-test SSH verified Puma remained responsive and Flow2Keyboard was still attached to interface 2. The permanent installation passed its first-boot typing test.
