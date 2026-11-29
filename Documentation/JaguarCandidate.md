# Jaguar interface 2 candidate

The standalone Flow2Keyboard KEXT attaches a keyboard service to the stock IOUSBHIDDriver on the Flow 2. IOKit checks the VID and PID. The driver also checks the USB parent for VID `0x388d`, PID `0x0023` and interface number 2 before subscribing. It uses Jaguar's existing HID input queue for one-bit keyboard-page elements and dispatches changes through IOHIKeyboard with the AppleUSBKeyboard ADB keymap. It does not change USB configuration, send HID protocol requests, or replace an Apple extension. The stock driver remains responsible for reading and parsing reports. Each ADB key tracks how many physical elements are down, since Jaguar's Apple mapping aliases the left and right modifiers.

This first candidate covers keyboard-page input. Consumer-page events such as the observed F1-without-Fn brightness usage are outside the candidate. German layout, duplicate events, reconnect and sleep/wake remain unverified. It has never been loaded. A clean offline symbol check does not establish kext linker or runtime compatibility.

## Rebuild

Obtain the following unmodified archives on a modern workstation and stage them on the G5 alongside the LegacyHID source. The G5's system curl cannot negotiate TLS with the GitHub archive host.

- [IOHIDFamily-33](https://github.com/apple-oss-distributions/IOHIDFamily/tree/IOHIDFamily-33)
- [XNU-344](https://github.com/apple-oss-distributions/xnu/tree/xnu-344)

Run from the repository root on the G5. The build uses Jaguar's IOKit, libkern, IOHIDFamily and IOHIDSystem source headers and local wrappers for Jaguar’s C++ runtime entry points. The candidate is emitted as one object without an intermediate relocatable link. Generated Mach headers and other fallback declarations come from the installed 10.3.9 SDK. Apple GCC 3.3 builds static KEXT objects for 32-bit PPC with a 750 instruction baseline and AltiVec disabled.

```sh
XNUROOT=xnu-xnu-344 Scripts/build-jaguar.sh IOHIDFamily-IOHIDFamily-33 Build/Jaguar
```

Set `LEGACYHID_DEBUG=1` for an attachment message with the subscription count. The extension does not log keystrokes.

Collect read-only copies of `/mach_kernel`, `/System/Library/Extensions/IOHIDFamily.kext` and `/System/Library/Extensions/IOHIDSystem.kext` from the exact Jaguar build in a private directory, preserving the relative paths. On the G5, run:

```sh
Scripts/validate-jaguar.sh Build/Jaguar/Flow2Keyboard.kext /path/to/jaguar-reference
```

On 6C115, the validator confirmed the plist, PPC/ALL Mach-O object, Jaguar constructor and destructor sections, module info symbol, and all 389 undefined symbols in 0.1.2 against the copied kernel and HID binaries. Offline checks do not run the Jaguar loader. The reference binaries stay private.

## First hardware test

Wait for approval before staging or loading the KEXT on the Cube. Use a temporary load from a staging directory, with a known-good keyboard connected and SSH open. Verify the alternate boot path first. Replug the Flow 2 if a match needs to be triggered, then check for a Flow2Keyboard service under interface 2 and confirm real text input, key release, modifiers and a three-key chord. Check the stock Apple keyboard and mouse and check for duplicate Flow 2 events.

The proposed first test leaves system extension directories and caches untouched. If an unload is needed, disconnect the Flow 2 first and check that its service detached. A reboot to the original configuration clears a temporary load if an unload fails. Request approval for that reboot. See [recovery](Recovery.md).

## Jaguar linker preflight

The 0.1.0 attempt produced no loaded service. In a Jaguar no-load link at a test address beyond the PowerPC direct-branch range, the linker reported relocation overflows. Build 0.1.1 enables long-branch relocations. The Leopard build tools emitted JBSR relocation warnings, but Jaguar's own no-load linker resolved the same test placement and wrote the symbol image with valid module start and stop addresses. The preflight used `-n` and did not run the extension. Actual privileged load and matching remain pending.

## Candidate withdrawn

Version 0.1.1 panics in the C++ module start wrapper before device matching. The Leopard G5's relocatable link converts a far-call relocation into a recursive self-call. Candidate 0.1.0 also failed to load. Neither build is suitable for another load attempt. See the [post-recovery diagnosis](../Diagnostics/Jaguar/README.md#temporary-kext-load-and-recovery).

A replacement build must preserve the Jaguar far-call relocation through the final build stage. Options include a Jaguar-era relocatable linker or a single compilation unit that avoids the intermediate relocatable link. Before requesting another load, compare the compiler object, final object, and Jaguar no-load linked image, checking the resolved branch targets in the startup, teardown, and driver paths. The previous plist, undefined-symbol, and no-load link checks alone missed this defect.

## Replacement candidate 0.1.2

The G5 build preserves the compiler's PowerPC JBSR relocations by compiling the driver, module metadata and startup/teardown wrappers as one object. Jaguar 6C115 generated no-load symbol images at the prior panic base `0x1b223000` and at a distant placement `0x20000000`. The [branch verifier](../Scripts/verify-jaguar-branches.py) checks the object's text branch relocations against the disassembly of each Jaguar-linked image, looking through far-call stubs and comparing against the actual kernel and HID dependency symbols.

All 45 relocated branch targets resolved as expected in both images. At the prior panic base the startup branch goes from `0x1b224e20` through its trampoline at `0x1b224e34` to `OSRuntimeInitializeCPP` at `0x00251c50`. The stop branch goes from `0x1b224e50` through `0x1b224e64` to `OSRuntimeFinalizeCPP` at `0x00251bcc`. A regression check redirected the startup call to its own entry and the verifier rejected the modified disassembly.

To rerun verification, collect G5 `otool -rv` and `otool -tv` output for the candidate as `object.reloc` and `object.text`. Collect `nm -g` output for Jaguar's `/mach` as `kernel.symbols`. For each placement, disassemble the candidate's Jaguar `kextload -n -s` symbol image with `otool -tv` to `<placement>.text` and write `nm -g` output for its IOHIDFamily and IOHIDSystem symbol images to `<placement>.symbols`. Run the verifier on a workstation with Python 3.8 or later.

The build was copied to a user-owned preflight directory. The no-load run could link but did not execute the KEXT or initiate matching. SSH confirmed the extension absent from kextstat after both checks. Hardware load and keyboard output remain unverified.

## Why 0.1.2 did not attach

A read-only PowerPC user-space probe used Jaguar's IOServiceGetMatchingServices with the complete staged personality dictionary. It returned the Flow 2 IOUSBHIDDriver providers on interfaces 1 and 2. A class-only control also returned unrelated devices, and a control with Jaguar's native VID/PID matching keys returned the same two Flow 2 providers. The live IOCatalogue contained the LegacyHID personality. These checks establish that interface 2 passes passive matching. They do not observe the later class allocation, probe, or start callbacks. No LegacyHID allocation or startup message appeared in the logs.

The candidate has a deterministic startup failure once it reaches subscription. Jaguar's IOHIDDevice publishes its `Elements` property as the root IOHIDElement's child array. Each entry is an IOHIDElement object inside the kernel. IOHIDElement::serialize creates dictionary-shaped representations for ioreg and user-space IOHIDLib. The 0.1.2 kernel driver casts each live object to OSDictionary, skips every failed cast, and exits start with zero subscriptions. The user-space diagnostic succeeded because it saw the serialized representation.

A follow-up should traverse the exact IOHIDFamily-33 element objects, verify every required method against the Cube's exports, and add stage-level diagnostics for probe, mapping, subscriptions and startup without logging keys. No replacement was loaded during this investigation. Jaguar remained responsive, and a later kextstat no longer listed 0.1.2 without a corresponding reboot. The observed module disappearance does not establish its unload mechanism.

Source references include [Jaguar's property publication](https://github.com/apple-oss-distributions/IOHIDFamily/blob/IOHIDFamily-33/IOHIDFamily/IOHIDDevice.cpp#L900), [child insertion](https://github.com/apple-oss-distributions/IOHIDFamily/blob/IOHIDFamily-33/IOHIDFamily/IOHIDElement.cpp#L440) and [element serialization](https://github.com/apple-oss-distributions/IOHIDFamily/blob/IOHIDFamily-33/IOHIDFamily/IOHIDElement.cpp#L505).

## Replacement candidate 0.1.3

The kernel driver now walks the live IOHIDElement tree. It uses the exact Jaguar IOHIDFamily-33 layout for the page, field width and usage range, matching the usage calculation in Jaguar's serializer. It still subscribes only to mapped one-bit keyboard elements and publishes the keyboard service only on the confirmed VID/PID and interface 2. Startup messages report the candidate interface, queue mapping or timer failure, number of element roots and subscriptions, and whether keyboard service startup succeeded. They do not include key values.

GCC 3.3 on the G5 emitted one 32-bit PPC object. All 390 undefined symbols were found in the Jaguar providers. Jaguar 6C115 produced no-load images at `0x1b223000` and `0x20000000`. All 44 relocated text branches at each placement resolved to their expected destinations, including both C++ runtime entry points. The candidate is staged in a user-owned preflight directory. Before and after verification, kextstat confirmed LegacyHID was unloaded. Attachment and actual keyboard events require a later approved test.
