# USB keyboard path

The host controller enumerates the device. The device-level configuration driver selects a configuration and publishes its interfaces. The USB HID driver matches a HID interface and obtains its report descriptor. The HID family parses the descriptor, then uses it to decode reports read from the interrupt-IN endpoint. Keyboard services translate resulting elements into key events.

Use the device and interface registry entries to establish matching, then read requests and interrupt traffic to establish delivery, then compare HID and keyboard events to establish interpretation. A visible USB device is only evidence for the first stage.
