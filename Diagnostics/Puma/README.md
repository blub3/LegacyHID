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
