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
