# Tiger connected capture

The Cube (`PowerMac5,1`) runs Mac OS X 10.4.11 build `8S165`, Darwin 8.11.0, XNU 792.24.17 PPC. Loaded IOUSBFamily and the composite driver were version 2.8.1, IOUSBHIDDriver was 2.5.5, and IOHIDFamily was 1.4.13. Apple maps the OS release to IOUSBFamily-281.4.1 and IOHIDFamily-185.38.

The wired Flow 2 (`0x388d:0x0023`) remained on the same physical port. Tiger published the same three interface class/subclass/protocol tuples as [Jaguar](../Jaguar/README.md) under configuration 1, alternate setting 0.

| Interface | Endpoints | Tiger attachment | Input / output / feature maximum (bytes) | Parsed element report IDs |
| --- | ---: | --- | --- | --- |
| 0 | 1 | IOUSBHIDDriver → IOHIDInterface → IOHIDEventDriver → IOHIDKeyboard | 8 / 1 / 0 | 0 |
| 1 | 2 | IOUSBHIDDriver → IOHIDInterface, vendor-defined usage | 32 / 32 / 0 | 0 |
| 2 | 1 | IOUSBHIDDriver → IOHIDInterface → IOHIDEventDriver → IOHIDPointing and IOHIDKeyboard | 32 / 2 / 1 | 0, 2, 3, 4, 6 |

The report IDs are from the registry's parsed element properties. Zero does not establish an explicit zero prefix on the wire. The Tiger system log excerpt supplied no USB/HID messages. The capture includes no raw report descriptors, endpoint addresses, packet sizes or intervals, control transfers, or keypress data. Working Tiger input remains a user observation.
