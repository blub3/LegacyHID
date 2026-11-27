# Tiger connected capture

The Cube (`PowerMac5,1`) runs Mac OS X 10.4.11 build `8S165`, Darwin 8.11.0, XNU 792.24.17 PPC. Loaded IOUSBFamily and the composite driver were version 2.8.1, IOUSBHIDDriver was 2.5.5, and IOHIDFamily was 1.4.13. Apple maps the OS release to IOUSBFamily-281.4.1 and IOHIDFamily-185.38.

The wired Flow 2 (`0x388d:0x0023`) remained on the same physical port. Tiger published the same three interface class/subclass/protocol tuples as [Jaguar](../Jaguar/README.md) under configuration 1, alternate setting 0.

| Interface | Endpoints | Tiger attachment | Input / output / feature maximum (bytes) | Parsed element report IDs |
| --- | ---: | --- | --- | --- |
| 0 | 1 | IOUSBHIDDriver → IOHIDInterface → IOHIDEventDriver → IOHIDKeyboard | 8 / 1 / 0 | 0 |
| 1 | 2 | IOUSBHIDDriver → IOHIDInterface, vendor-defined usage | 32 / 32 / 0 | 0 |
| 2 | 1 | IOUSBHIDDriver → IOHIDInterface → IOHIDEventDriver → IOHIDPointing and IOHIDKeyboard | 32 / 2 / 1 | 0, 2, 3, 4, 6 |

The report IDs are from the registry's parsed element properties. Zero does not establish an explicit zero prefix on the wire. The Tiger system log excerpt supplied no USB/HID messages. The capture includes no raw report descriptors, endpoint addresses, packet sizes or intervals, control transfers, or keypress data. Working Tiger input remains a user observation.

## Controlled keypress capture

The companion [capture helper](../../Scripts/capture-hid-elements.c) was compiled on the G5 with GCC 4.0.1, the 10.4u SDK and a 10.4 deployment target. It opens the matched HID services in shared mode and subscribes to parsed input events. To build on the G5 from the repository root:

```sh
/usr/bin/gcc-4.0 -Wall -Wextra -arch ppc -mmacosx-version-min=10.4 \
  -isysroot /Developer/SDKs/MacOSX10.4u.sdk \
  -framework IOKit -framework CoreFoundation \
  Scripts/capture-hid-elements.c -o capture-hid-elements
```

The queues on interfaces 0 and 2 both started. With the Flow 2, the A, S and D taps, Left Shift+A and the three-key chord produced press and release events on interface 2, report ID 6, keyboard usage page `0x07`. F1 without Fn produced consumer-page usage `0x70` on interface 2, report ID 4. Interface 0 produced zero events for the tested keys during this sequence. The recorded events are decoded HID values. The timestamps and ordering among changes in one hardware report, the report descriptor bytes, and raw USB transfers were outside this capture.

The original Tiger build used its newer IOHIDLib API. The [Jaguar adaptation](../Jaguar/README.md#controlled-keypress-capture) uses the base API and observes the generic HID interface. It cannot observe Jaguar’s AppleUSBKeyboard interface directly.
