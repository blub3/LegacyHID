# Puma baseline

SSH captured the unplugged baseline with the Puma-specific host key. The Cube (`PowerMac5,1`) ran Mac OS X 10.1 build `5G64`, Darwin 1.4, XNU 201 PPC, from disk0s12 with 20,391,496 KiB free. The Apple keyboard appeared in the USB registry. The Flow 2 was absent. Puma supplies `/usr/sbin/kmodstat`; it requires root on this installation, so the unprivileged capture could not enumerate loaded modules.

| Installed bundle | Version |
| --- | --- |
| IOUSBFamily | 1.8.4 |
| IOHIDFamily | 1.1 |
| AppleUSBComposite | 1.8.4 |
| AppleUSBKeyboard | 1.8.4 |
| IOUSBHIDDriver | 1.8.3 |

Installed bundle dependencies are present in the raw capture. The running system matches the Apple 10.1 source manifest for XNU-201 and IOHIDFamily-8.3.

Start with the known-good Apple keyboard and the Flow 2 USB cable detached. After identifying the running Puma build and verifying its SSH identity, capture the disconnected state with `Scripts/collect-diagnostics.sh`. Repeat after connecting the Flow 2 in wired mode on the same port used in Jaguar. Check configuration, all HID interfaces, their driver attachments and relevant log changes. If interface 2 is present, test whether it publishes keyboard elements and whether a Puma-compatible observer sees the actual key events. This distinguishes missing USB/HID input from the missing keyboard service seen on Jaguar.

The Apple Puma release manifests list IOHIDFamily-8.3. This source has HID element publication, report ID dispatch and an event queue API. Its IOHIDElement fields differ from Jaguar's, including 16-bit usage fields and array index handling. These sources support investigating the same driver design with Puma-specific headers and symbol validation, conditional on what the device does on the running Cube. They do not establish that Puma sees the same reports. The matching IOUSBFamily source remains unlocated in the Apple release manifests. [Apple IOHIDFamily-8.3](https://github.com/apple-oss-distributions/IOHIDFamily/tree/IOHIDFamily-8.3) · [Release map](../../Upstream/README.md).

## Connected capture

The disconnected baseline had no Flow 2 or corresponding interface subtree. After the same-port wired reconnect, Puma 5G64 detected `0x388d:0x0023`. AppleUSBComposite published all three interfaces under configuration 1. AppleUSBKeyboard attached to interface 0 (class/subclass/protocol 3/1/1), and IOUSBHIDDriver attached to interfaces 1 and 2 (both 3/0/0). No keyboard service appeared below the interface 2 HID driver. Its primary usage was Generic Desktop / Mouse, and its element tree included keyboard inputs.

Puma published 248 keyboard-page input element entries on interface 2, the same count as the Jaguar baseline. The entries include A (usage 4, cookie 881), D (usage 7, cookie 884), S (usage 22, cookie 899), and Left Shift (usage 225, cookies 870 and 1102). Each of these entries reports a one-bit `Size` on Puma. The corresponding Jaguar entries have different cookies and also expose `ReportSize`. Neither capture publishes report IDs for these entries. The filtered USB/HID system log excerpt was unchanged between captures.

The enumeration, attachment and lack of an interface 2 keyboard service match the original Jaguar observations. This capture shows descriptor-derived elements. It does not establish that Puma processes physical key reports successfully. A controlled user-space element capture with a Puma-compatible observer can answer that before any driver changes.

## Live capture setup

The shared-mode capture helper was compiled on the G5 as a PPC executable with a 10.1 deployment target and the 10.3.9 SDK. The first build could not start because Puma's IOKit does not export `kIOMasterPortDefault`. The updated helper obtains the port with `IOMasterPort`. On Puma 5G64 it successfully queued seven selected elements from interface 2 and began a 180-second capture. This verifies that element subscription works. The event result depends on the controlled key sequence.

The tester observed no text in TextEdit. The live capture nevertheless recorded A, S and D press and release, Left Shift+A, and all three chord keys down before release, all on interface 2, keyboard usage page 7. The F1 tap without Fn produced no recorded consumer-page usage 0x70. The helper only subscribed to selected usages, so this does not rule out other consumer events. Puma did not expose report IDs in the element properties.

The initial helper emitted user-space allocator warnings because IOHIDLib-8.3 sets the long-value size to zero without initializing the pointer. The logged scalar fields had already been populated by IOHIDLib. The helper now zeros the event before dequeue and frees the optional pointer only for a nonzero long-value size. The correction was rebuilt on the G5; this recorded sequence was taken with the earlier helper.

Puma delivers the decoded keyboard elements needed for the tested keys. No keyboard service appeared beneath interface 2, and the physical test produced no foreground text. Together the evidence supports investigating a Puma-specific keyboard event service for interface 2.

A separate [Puma build and no-load verification](../../Documentation/PumaCandidate.md) is ready for an approved temporary test.

## Temporary 0.1.0 hardware test

The approved temporary load was performed on Mac OS X 10.1 build 5G64 with the Flow 2 unplugged. The loader and privileged module snapshot confirmed Puma 0.1.0 loaded from a temporary directory. After wired reconnect on the same port, Puma remained responsive, and its log reported four element roots, 127 subscriptions, and a successful keyboard service start on interface 2.

In TextEdit, the tester observed `asd` from A, S and D, and `A` from Left Shift+A. The three-key chord stopped typing when released. No missing or duplicated letters were reported. After the test, SSH confirmed Puma was responsive and Flow2Keyboard still appeared beneath the stock IOUSBHIDDriver on interface 2. SSH verified attachment, and the tester observed foreground text. The additional temporary tests below cover the extended keys, German layout, and detach and reconnect. Permanent loading and consumer controls remain unverified.

## Extended temporary 0.1.0 tests

- **Command passed.** On Puma 5G64 with temporary 0.1.0 attached to interface 2, the tester used the Flow 2 in TextEdit. Command+A selected the line, and Command+C and Command+V produced two lines of `command test`.
- **Option passed.** In TextEdit on the Flow 2, Option+Left moved to the start of `three`, then `two`. After Option was released, Left moved the cursor one character.
- **Function row.** With F1, F2 and F5 in Terminal, the Apple keyboard and the Flow 2 with Fn held produced escape sequences. The Flow 2 without Fn produced blank output. The exact per-key sequences and consumer-control actions were not verified.
- **German layout passed.** On Puma with German input selected, both the Flow 2 and Apple keyboard typed `zyäöüß<` in TextEdit. After the test, SSH confirmed that the temporary Flow2Keyboard service was still attached to interface 2 and the Apple keyboard remained visible.
- **Detach passed.** With the Flow 2 unplugged, SSH confirmed Puma stayed responsive and neither the Flow 2 USB device nor its Flow2Keyboard service appeared in the registry. The Apple keyboard remained visible and the tester confirmed it still typed in TextEdit. The unprivileged SSH check could not determine whether Puma had unloaded the module.
- **Reconnect passed.** Puma logged a fresh interface 2 keyboard service start with 127 subscriptions after the same-port wired reconnect. The tester confirmed that the Flow 2 typed `asd` exactly once in TextEdit. Post-test SSH showed Puma stayed responsive and the Flow2Keyboard service was still attached to interface 2. No permanent bundle was present in the system extension directory. The test did not establish whether the temporary module had unloaded during the disconnect.
