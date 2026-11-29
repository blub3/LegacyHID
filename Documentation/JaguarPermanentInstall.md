# Permanent LegacyHID 0.1.3 installation on Jaguar

**Status: installed. First boot, automatic reload after disconnect, and typing passed.** On the Cube, Jaguar 10.2 build 6C115 is on `/dev/disk0s13`, HFS+, volume **Mac OS X 10.2**. The temporary load ended during the Tiger recovery rehearsal. The two existing extension caches are `/System/Library/Extensions.mkext` and `/System/Library/Extensions.kextcache`. There is no `/System/Library/Caches/com.apple.kernelcaches` directory on the observed Jaguar volume.

The installed destination would be `/System/Library/Extensions/Flow2Keyboard.kext`. Its ID is `org.legacyhid.Flow2Keyboard`. Use the tested Jaguar 6C115 build with the following MD5 digests. The standalone bundle requires no replacement of AppleUSBKeyboard, IOUSBFamily, IOHIDFamily or IOHIDSystem.

| Bundle file | MD5 |
| --- | --- |
| Contents/MacOS/Flow2Keyboard | `e98a441d22e4db2a4baa9b215cafceac` |
| Contents/Info.plist | `1e6a6bf4aa69afc6f8477f73cd845923` |

## Recovery readiness before writes

- Keep the known-good wired Apple keyboard connected. Leave the Flow 2 unplugged for the first boot after installation and for recovery.
- The Cube has successfully run Tiger 10.4.11 build 8S165. The observed Tiger partition is `/dev/disk0s11`. Before writing to Jaguar, verify that the Cube's Startup Manager lets you start Tiger with the Apple keyboard and that Tiger can mount the Jaguar partition read/write. A rehearsal reboot needs separate approval because it ends the current temporary load.
- The separate HFS+ **Backups** volume is on `/dev/disk1s16` with ample free space. Confirm from Tiger that it is accessible. Keep this plan available on the workstation or printed so it can be followed without Jaguar or SSH. [Apple Startup Manager instructions](https://support.apple.com/en-ca/guide/mac-help/mchlp1034/mac).
- Verify Jaguar's build, the absence of an installed bundle at the destination, the staged file hashes, and the observed Apple dependency versions (IOHIDSystem 1.2, IOHIDFamily 1.2, IOUSBFamily 1.9). Stop if any differ.
- Before changing Jaguar, create a fresh, dated directory under `/Volumes/Backups`. Record the current extension directory metadata and copy both existing cache files there, preserving modes, owners and timestamps. Verify each backup against its source with MD5 and a metadata listing. Record the backup path, startup partition and the absence of any prior LegacyHID bundle. No original Apple extension will be overwritten.

## Installation after approval

1. Stage the two verified bundle files on Jaguar's startup volume in a fresh, root-owned directory outside the extensions directory. Set root:wheel ownership, mode 0755 on directories and executable, and mode 0644 on Info.plist. Verify the hashes again and run Jaguar's `kextload -n -t` on the staged bundle. This is a preflight with no load or matching.
2. With the Flow 2 unplugged, move the staged bundle into the exact, previously absent destination. Verify its hashes and permissions there. Touch Jaguar's `/System/Library/Extensions` directory to mark the extension cache stale. The existing caches were backed up. If either has a timestamp that defeats invalidation, move it to the dated backup directory under a distinct name. Avoid forcing a live reload while the temporary instance might still be resident. [Apple cache invalidation guidance](https://developer.apple.com/library/archive/documentation/Darwin/Conceptual/KernelProgramming/booting/booting.html).
3. Once the physical restart is approved, boot Jaguar with the Flow 2 still unplugged. Confirm the Apple keyboard and SSH work. Plug in the Flow 2 and verify that Jaguar loads the installed bundle by ID, attaches it to interface 2, and types `asd` in TextEdit. An unloaded module before the device is connected is acceptable for a demand-matched driver.
4. To verify persistence beyond the temporary load, unplug the Flow 2 and wait until kextstat shows the module has unloaded. Reconnect and verify that Jaguar loads it again from the installed location and that typing works. Preserve the recovery backup. A freeze, panic, loss of Apple keyboard input or failure to load is a reason to stop the test and roll back.

## Rollback if Jaguar cannot boot

1. If the Cube is frozen, capture the panic screen, power it off, and unplug the Flow 2. Keep the Apple keyboard connected. Start while holding Option, select **Mac OS X 10.4** in Startup Manager, and boot Tiger.
2. In Tiger, use `mount` and Disk Utility to verify that the mounted **Mac OS X 10.2** volume is Jaguar's partition, observed as `/dev/disk0s13` on this Cube. It must be mounted read/write. Confirm its own `System/Library/CoreServices/SystemVersion.plist` contains build `6C115`. If the volume is mounted under a different name, substitute the verified mount path below. **Never use Tiger's root directory as the target.** If Jaguar's volume cannot mount, stop without writing to another volume.
3. In Tiger Terminal, run the following as an administrator. It moves the added bundle and any caches from the failed attempt into a quarantine directory on the Jaguar volume, preserving them for diagnosis. The pre-install backup remains on **Backups**.

   ```sh
   sudo /bin/sh <<'ROLLBACK'
   set -eu
   jaguar='/Volumes/Mac OS X 10.2'
   library="$jaguar/System/Library"
   extensions="$library/Extensions"
   test "$jaguar" != /
   test -d "$extensions"
   grep -q '<string>6C115</string>' "$library/CoreServices/SystemVersion.plist"
   quarantine=$(mktemp -d "$jaguar/private/var/tmp/LegacyHID-rollback.XXXXXX")
   if [ -d "$extensions/Flow2Keyboard.kext" ]; then
       mv "$extensions/Flow2Keyboard.kext" "$quarantine/"
   fi
   for cache in Extensions.mkext Extensions.kextcache; do
       if [ -f "$library/$cache" ]; then
           mv "$library/$cache" "$quarantine/"
       fi
   done
   touch "$extensions"
   test ! -e "$extensions/Flow2Keyboard.kext"
   printf 'Quarantine: %s\n' "$quarantine"
   ROLLBACK
   ```

4. Boot Jaguar with the Flow 2 unplugged. Jaguar can rebuild its extension caches from the stock extension directory. Verify the Apple keyboard, confirm SSH access, and check that `kextstat` has no `org.legacyhid.Flow2Keyboard` entry. Revisit the verified pre-install cache copies only if Jaguar fails to rebuild its caches and the recovery diagnosis supports restoring them. Use Jaguar's cache tools for Jaguar.

If Jaguar still boots and you want to revert, use the same Tiger rollback path. It avoids unloading an active keyboard KEXT in the running Jaguar kernel.

## Pre-install backup completed

On 29 November 2026 the Cube was running Jaguar 6C115 from disk0s13. The permanent destination was empty and the stock dependencies matched the plan. Both caches were archived to `/Volumes/Backups/LegacyHID-6C115-20261129.iuP9Yc/jaguar-cache-backup.tar`. The tar entries preserve original root:wheel ownership, modes and timestamps. Extracted copies in the backup directory compared byte for byte with the live Jaguar cache files. A private workstation copy matched the backup archive MD5 `164fef38d6cf9107d9e8e71848eb9565`. The next gate is the live Tiger recovery boot and a check that Tiger can mount Jaguar read/write.

## Tiger recovery rehearsal completed

Tiger 10.4.11 build 8S165 booted from disk0s11 with the Apple keyboard. SSH confirmed Jaguar 6C115 mounted at `/Volumes/Mac OS X 10.2` from disk0s13 and Backups mounted from disk1s16. A disposable file under Jaguar's `private/var/tmp` was written, read back and removed from Tiger. The archive on Backups matched the recorded MD5 and listed both original cache files. No permanent bundle was present on Jaguar. This rehearsal tested booting, mount access and backup availability. It did not execute rollback or modify Jaguar's extension directories or caches.

## Permanent bundle verified before restart

On 29 November 2026, SSH verified the installed 0.1.3 bundle on Jaguar 6C115 (disk0s13). The executable and plist matched the tested digests. Every installed directory and the PPC Mach-O executable had mode 0755, the plist had mode 0644, and all five entries were root:wheel. The Extensions directory was newer than both cache files, marking them stale. The verified cache backup remained accessible. The Apple keyboard was present, the Flow 2 was unplugged, and LegacyHID was unloaded. Boot and demand matching remain to be tested.

## First boot after installation

Jaguar 6C115 booted from disk0s13 with the Flow 2 unplugged. The tester confirmed the Apple keyboard works and SSH confirmed the installed binary and plist still match 0.1.3. The I/O catalogue contained the Flow2Keyboard personality while the module was unloaded. Both cache timestamps advanced. At the time of the check, Extensions.kextcache was populated and Extensions.mkext was zero bytes. The Cube booted successfully, and demand loading remains the next test.

After the first-boot check showed 0.1.3 unloaded, the tester reconnected the Flow 2 on the same port without running the temporary loader. SSH then showed 0.1.3 loaded, Flow2Keyboard attached below the stock IOUSBHIDDriver on interface 2, and a fresh startup log with 127 subscriptions. The installed bundle was available to Jaguar's extension catalogue. The logs identified the module and attachment but did not print the filesystem path used by the loader. The tester confirmed the Flow 2 typed `asd` exactly once in TextEdit. Post-test SSH confirmed Jaguar remained responsive and LegacyHID 0.1.3 was still attached to interface 2. The permanent installation has passed its first-boot typing test. The long-disconnect retest is recorded below.

## Automatic reload after a long disconnect

The monitor recorded detach at 18:53:23 CET with module 76 still resident. A direct SSH check confirmed unload by 18:54:22 while the Flow 2 was still absent. At 18:55:39, a same-port wired reconnect brought back version 0.1.3 as module 78 at a different address. The tester confirmed no manual loader was run. The I/O Registry showed Flow2Keyboard attached to interface 2, and Jaguar logged a fresh keyboard service start with 127 subscriptions. Automatic reload and attachment passed. The tester confirmed that the Flow 2 typed `asd` exactly once in TextEdit. Post-test SSH confirmed version 0.1.3 was still loaded as module 78 and Flow2Keyboard was attached to interface 2. The automatic reload and typing test passed.
