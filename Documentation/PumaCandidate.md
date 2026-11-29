# Puma interface 2 candidate

LegacyHID Puma 0.1.0 is a separate KEXT for Mac OS X 10.1 build 5G64. The bundle ID is `org.legacyhid.Flow2KeyboardPuma`. It reuses Jaguar's interface 2 design and Apple key map. It uses IOHIDFamily-8.3's element layout and its array index when deriving a usage, and declares Puma's 1.1 HID and kernel dependencies. It matches the Flow 2 VID/PID and checks interface 2 before subscribing. Consumer controls remain outside the candidate.

Puma's stock kernel and USB keyboard object use the GCC 2.95 C++ ABI. The G5's preinstalled GCC 3.3 cannot produce that ABI. Apple's December 2001 Developer Tools compiler and SDK were extracted into a private directory on the G5 without system-wide installation. The media archive matched its published MD5, `8ac7e87e70cccfe29f5d6683e1c7c972`. The build emits one 32-bit PPC object with long branch relocations and uses the Puma headers. [Apple compiler compatibility guidance](https://developer.apple.com/library/archive/documentation/Porting/Conceptual/PortingUnix/compiling/compiling.html) · [Archived Apple Developer Tools media](https://oldapplestuff.com/repo/Macintosh/Macintosh_Garden/apps/?hash=1&page=11&per_page=100) · [IOHIDFamily-8.3 source](https://github.com/apple-oss-distributions/IOHIDFamily/tree/IOHIDFamily-8.3).

## Rebuild on the G5

Extract `usr/bin/cc`, `usr/bin/as`, and `usr/libexec/gcc/darwin/ppc` from the DevTools package and `System/Library/Frameworks/Kernel.framework/Versions/A/Headers` from DevSDK into a private directory. Stage the IOHIDFamily-8.3 source tree separately. Run from the repository root:

```sh
Scripts/build-puma.sh /path/to/private/devtools IOHIDFamily-IOHIDFamily-8.3 Build/Puma
```

The build was checked against read-only copies of the exact Cube 5G64 kernel and IOHIDSystem/IOHIDFamily binaries from Puma. All 390 undefined symbols resolved against those providers. The private SDK header emitted one unused-parameter warning.

## No-load verification

Puma's kextload lacks Jaguar's no-load flag. Instead the Cube generated linked symbol images with `/usr/sbin/kmodsyms -k /mach`, passing explicit synthetic addresses for IOHIDSystem (`0x18000000`), IOHIDFamily (`0x18100000`) and the candidate (`0x1b223000`, then `0x20000000`). Link the IOHIDSystem image first, link the IOHIDFamily image with IOHIDSystem as a dependency, and link the candidate with both dependencies in that order. The tools were run as the unprivileged Puma SSH account. No kextload or kmodload operation ran.

The branch verifier described in [Jaguar's verification procedure](JaguarCandidate.md#replacement-candidate-012) checked the relocated branches against the Puma symbol images and kernel symbols. All 42 relocated text branches resolved correctly at both placements. The startup and teardown routines reached `OSRuntimeInitializeCPP` at `0x00202200` and `OSRuntimeFinalizeCPP` at `0x0020217c`, respectively. The temporary hardware test below verified attachment and basic typing. The preflight bundle remains in a user-owned Puma directory. The approved test loaded a root-owned temporary copy outside the extension directories. Jaguar source and its installed volume were unchanged.

See the [temporary hardware test](../Diagnostics/Puma/README.md#temporary-010-hardware-test) for the post-load results.
