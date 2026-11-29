# LegacyHID

LegacyHID adds wired USB keyboard support for the Lofree Flow 2 on early PowerPC Mac OS X. It preserves Apple's USB HID transport and adds a keyboard service for interface 2 of device `388d:0023`, where both operating systems already decode the keyboard reports.

## Tested builds

| Tested OS build | Direct download | Hardware validation |
| --- | --- | --- |
| Mac OS X 10.2 Jaguar, build `6C115` | [Jaguar 0.1.3 for 6C115](https://github.com/blub3/LegacyHID/releases/download/jaguar-v0.1.3/LegacyHID-Jaguar-6C115-0.1.3.tar.gz) | Power Mac G4 Cube. Installed startup, basic typing, and automatic reload after disconnect passed. |
| Mac OS X 10.1 Puma, build `5G64` | [Puma 0.1.0 for 5G64](https://github.com/blub3/LegacyHID/releases/download/puma-v0.1.0/LegacyHID-Puma-5G64-0.1.0.tar.gz) | Power Mac G4 Cube. Installed startup, automatic attachment, and basic typing passed. |

Temporary tests on both systems also covered Shift and key chords, Command, Option, the German layout, and unplug/reconnect. The tested function keys produced Terminal escape sequences with Fn held. This driver handles keyboard-page input. Consumer controls, sleep/wake, and other OS builds remain unverified. See the [compatibility matrix](Documentation/Compatibility.md) for test records.

## Install and recover

Use the release archive for your exact OS build. Before installing, keep a known-good wired Apple keyboard available, verify an alternate boot volume can mount the target partition read/write, and back up the target's extension cache. The standalone KEXT goes in the target system's `/System/Library/Extensions` directory. Apple extensions remain in place.

Follow the [Jaguar installation and rollback guide](Documentation/JaguarPermanentInstall.md) or the [Puma installation and rollback guide](Documentation/PumaPermanentInstall.md). Those guides record the Cube's partition layout and test procedure. The accompanying install scripts are specific to that Cube and its verified backups.

## Source and verification

- [Release archives and checksums](Documentation/Releases.md)
- [Jaguar build and validation](Documentation/JaguarCandidate.md)
- [Puma build and validation](Documentation/PumaCandidate.md)
- [Diagnosis and driver architecture](Documentation/RootCauseAnalysis.md)
- [Apple source releases and license notices](Upstream/README.md)

Original LegacyHID files are covered by the [MIT license](LICENSE). The Apple-derived keymap retains its original notices and [APSL 1.2 terms](Upstream/Licenses/APSL-1.2.txt).
