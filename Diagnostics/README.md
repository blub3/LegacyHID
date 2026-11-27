# Collecting evidence on the Cube

Boot Jaguar and leave a known working keyboard available. Connect the Flow 2 in wired mode directly to the Cube, record the port and keyboard mode, then use the same path in Tiger. Disconnect the Flow 2 before the baseline capture. Reconnect it and wait about ten seconds for the second capture. In a local text editor, press and release a few test keys and record whether they generated input. Avoid typing credentials during any packet capture.

With the host key verified and SSH configured, run this from the repository root. Create one raw directory per OS. The collector streams the OS build, tools, loaded extensions, relevant plists, registry data and recent USB/HID logs to the workstation.

```sh
umask 077
mkdir -p Diagnostics/Jaguar/raw
ssh -T "$CUBE_SSH_DESTINATION" '/bin/sh -s' < Scripts/collect-diagnostics.sh > Diagnostics/Jaguar/raw/disconnected.txt
# Connect the keyboard, wait for enumeration and repeat.
ssh -T "$CUBE_SSH_DESTINATION" '/bin/sh -s' < Scripts/collect-diagnostics.sh > Diagnostics/Jaguar/raw/connected.txt
```

Repeat in Tiger and then Puma. Use USB Prober if installed to export device and configuration descriptors and collect HID report descriptor bytes per interface. Record configuration and alternate setting, interface class/subclass/protocol, interrupt endpoint address/interval/max packet size, report IDs and lengths, and keyboard usages. If tooling cannot retrieve report bytes, record the gap and assess a version-matched IOKit user-space probe. A passive USB trace can distinguish requests and input reports without opening the interface or detaching its driver.

Keep raw captures private. Commit reviewed findings in the OS directory's README.md with the OS build, source versions, VID/PID, attachment tree, relevant errors and input observations. Remove serial numbers, local account names, hostnames, addresses, and unrelated device details.
