# Jaguar connected capture

The Power Mac G4 Cube (`PowerMac5,1`) runs Mac OS X 10.2 build `6C115`, Darwin 6.0, XNU 344 PPC. The startup volume had 16,199,180 KiB available. The standard paths queried did not show Project Builder, GCC or an SDK.

The Flow 2 enumerated as VID `0x388d`, PID `0x0023`, `bcdDevice=0x0002`, with one configuration and a 64-byte endpoint-zero maximum packet. AppleUSBComposite published three HID interfaces under configuration 1.

| Interface | Class/subclass/protocol | Attached driver | Published primary usage |
| --- | --- | --- | --- |
| 0 | 3/1/1 | AppleUSBKeyboard, with IOHIDKeyboardDevice | Generic Desktop / Keyboard |
| 1 | 3/0/0 | IOUSBHIDDriver | Vendor-defined page `0xff60`, usage `0x61` |
| 2 | 3/0/0 | IOUSBHIDDriver | Generic Desktop / Mouse |

Interface 0 showed alternate setting 0 and one endpoint. Its endpoint descriptor and report bytes were unavailable from this registry capture. Recent logs showed generic HID startup for the device. They supplied no key report bytes or associated transfer failures.

Loaded IOUSBFamily, AppleUSBComposite, AppleUSBKeyboard, and IOUSBHIDDriver were version 1.9. IOHIDFamily was 1.2. The AppleUSBKeyboard plug-in binary was a PPC Mach-O object. Its bundle declares IOHIDSystem 1.0 and IOUSBFamily 1.8.4 minimum dependencies. This attached-state capture did not include a controlled keypress, a disconnected baseline, or a USB trace.

## Controlled keypress capture

The [capture helper](../../Scripts/capture-hid-elements.c) was built on the G5 with GCC 4.0.1, the 10.3.9 SDK, and a 10.2 deployment target. It uses the base IOHIDLib interface and subscribes to selected elements from the Flow 2’s generic HID service, without seizing the device.

Jaguar delivered parsed press and release events on interface 2 for A, S, D, Left Shift+A, and the A+S+D chord. It also delivered consumer-page usage `0x70` for F1 without Fn. The chord showed all three letters down before the first release. This queue could not inspect the AppleUSBKeyboard service on interface 0. Jaguar did not publish the report ID on these element properties, so the helper logged it as unknown. The capture did not read raw USB frames or verify insertion into a foreground text document.

## Temporary KEXT load and recovery

Candidate 0.1.0 failed with PowerPC branch relocation overflow. Candidate 0.1.1 passed a no-load link but panicked on the approved temporary load. After a power cycle with the Flow 2 disconnected, Jaguar 6C115 accepted the known-good keyboard and SSH connections. Read-only checks found no LegacyHID module in kextstat and no Flow2Keyboard bundle under System/Library/Extensions. No KEXT was reloaded during investigation.

The photographed exception identifies module base `0x1b223000`, fault PC `0x1b224fdc` and repeated return address `0x1b224fe4`. With the Jaguar loader's 0x1000 text alignment, the PC is the stack-allocation instruction in the KEXT's C++ module start wrapper. The following instruction at `0x1b224fe0` branches back to the wrapper entry at `0x1b224fc4`. The return address is the next instruction. Every iteration consumes another 80-byte stack frame. This accounts for the repeated return addresses and corrupt-stack panic before driver matching.

The G5's cplus_start.o originally branches to a far-call trampoline and carries a JBSR relocation against OSRuntimeInitializeCPP. The G5's relocatable link replaces that relocation with a local BR24 branch to the start wrapper. The trampoline still has separate HI16/LO16 relocations, so Jaguar can link the object successfully while leaving the call misdirected. Disassembly of the already-generated Jaguar no-load symbol image independently shows the same self-call. The stop wrapper exhibits the same defect for OSRuntimeFinalizeCPP.

## Candidate 0.1.2 startup with Flow 2 disconnected

Jaguar 6C115 loaded and started Flow2Keyboard 0.1.2 from a temporary directory. The loader submitted its matching personality, kextstat listed the module and its two HID dependencies, and SSH remained responsive. The Flow 2 was absent from the USB registry for this startup check. This verifies module initialization only. Attachment and input require the subsequent reconnect test.

On reconnect, the Flow 2 enumerated and Jaguar stayed responsive, with 0.1.2 still listed in kextstat. Interface 2 showed IOUSBHIDDriver and its stock child service. No Flow2Keyboard service appeared. The key test was held because attachment was not verified.

## Candidate 0.1.3 keyboard test

On 29 November 2026, the Cube running Jaguar 10.2 build 6C115 started the temporary 0.1.3 KEXT with the Flow 2 unplugged. After a wired reconnect, the startup log recorded four HID element roots and 127 subscriptions on interface 2. The registry showed Flow2Keyboard below the stock IOUSBHIDDriver and an IOHIDSystem child. Interface 0 continued to show AppleUSBKeyboard.

Using the Flow 2 in an empty text document, the tester observed `asd` for individual A, S and D taps and `A` for Left Shift+A. The A+S+D chord stopped typing after release. No missing or duplicated letters were reported. SSH confirmed Jaguar remained responsive and 0.1.3 was still attached after the test. SSH verified driver and system state, while the tester observed the foreground text. The extended results below cover the later key and detach checks. Consumer controls, cold boot and sleep/wake remain unverified.

## Candidate 0.1.3 extended tests

Starting state verified over SSH on Jaguar 6C115. The temporary 0.1.3 module was loaded and Flow2Keyboard was attached on the Flow 2's interface 2 with the Apple keyboard connected.

| Check | Procedure | Result |
| --- | --- | --- |
| Command | Select all, copy and paste in a scratch TextEdit document using the Flow 2 | Passed. Command+A selected the line and Command+C followed by Command+V produced two lines of `command test`. |
| Option | Check Option+Left word movement and modifier release in TextEdit | Passed. Option+Left moved to the start of `three`, then `two`. After Option release, Left moved one character. |
| Function row | Compare F1, F2 and F5 in a Terminal `cat -v` session with the Apple keyboard and both Fn states on the Flow 2 | The Apple keyboard and Flow 2 with Fn produced escape sequences. The Flow 2 without Fn produced blank output. Individual sequences were not supplied, and consumer-control actions were not verified. |
| German layout | Compare Y/Z, umlauts, ß and the ISO extra key with German input selected | Passed. Both the Flow 2 and the Apple keyboard typed `zyäöüß<` in TextEdit. |
| Unplug | Verify the Flow 2 and legacy keyboard service leave the registry and the Apple keyboard remains usable | Passed. SSH verified both entries disappeared and 0.1.3 was still loaded. The tester confirmed the Apple keyboard typed in TextEdit. |
| Reconnect | Verify the same-port wired device, subscriptions and interface 2 service return, then repeat basic typing | Passed after a five-second disconnect while 0.1.3 remained loaded. In the earlier delayed test, Jaguar enumerated the device after the temporary module had unloaded. See the timed result below. |

Keep the extension temporary during these tests. Record the KEXT state before and after unplug. If Jaguar drops the temporary module while the device is absent, record that separately from an attachment failure.

The tester reported that the extended key checks looked fine overall, but the steps were mixed up and no per-key outputs were supplied. The table records the individual follow-up results. Before the detach test, SSH confirmed Jaguar remained responsive with 0.1.3 attached to interface 2.

The reconnect log at 16:54:14 contained a kextd lookup failure for `org.legacyhid.Flow2Keyboard`. Jaguar XNU-344 calls OSMetaClass::considerUnloads when the IOKit registry root becomes quiet. The delayed scan defaults to 60 seconds and destroys modules with zero references and no remaining class instances. The observed detach, disappearance from kextstat without reboot, and failed lookup on reconnect are consistent with this automatic unload path. The exact unload time was not captured. The development bundle lived in a temporary directory, and kextd could not locate it by identifier after unload.

The temporary retest will reconnect within five seconds after a verified detach and record the module index and address, USB enumeration, and presence of the Flow2Keyboard service. The timed interval tests reattachment of an in-memory module. The previous delayed reconnect already showed that a temporary module can become unavailable to kextd. No permanent installation is needed for this retest.

[Jaguar IOKit termination processing](https://github.com/apple-oss-distributions/xnu/blob/xnu-344/iokit/Kernel/IOService.cpp#L2827) and [delayed module unload scan](https://github.com/apple-oss-distributions/xnu/blob/xnu-344/libkern/c%2B%2B/OSMetaClass.cpp#L554).

### Timed reconnect result

Passed on Jaguar 6C115 with temporary LegacyHID 0.1.3. The tester reported `asd` before and after a five-second same-port wired disconnect, with no missing or duplicated letters. The SSH monitor recorded module 82 at `0x1b2a5000` before attachment. The post-test check showed the same module index and address with Flow2Keyboard attached to interface 2. Jaguar's system log recorded fresh starts and 127 subscriptions on interface 2 after the initial attach. The monitor did not record the brief disconnected interval during the timed cycle. The five-second interval and typed text are tester observations, corroborated by the fresh startup logs and post-test registry check.

The timed retest verifies reattachment and typing while 0.1.3 stays resident. The separate delayed reconnect case remains a limitation of this temporary setup.

After the German layout test, SSH confirmed 0.1.3 was still attached on interface 2. The successful load log points to a temporary bundle, and no Flow2Keyboard bundle was found in the system extension directories.
