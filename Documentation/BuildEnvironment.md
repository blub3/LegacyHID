# Build environment

The G5 is reachable with the dedicated project key and runs Mac OS X 10.5.8. It has Xcode 3.1.4, GCC 3.3/4.0.1/4.2.1, and SDKs from 10.3.9 through 10.5 in the standard directory. The Cube runs Jaguar 10.2 build 6C115. Its standard tool paths did not show a development toolchain. See the [G5 inventory](../Diagnostics/Leopard/README.md) and [Jaguar capture](../Diagnostics/Jaguar/README.md).

Apple maps this Jaguar build to IOUSBFamily-190.4.1, which includes `IOUSBFamily.pbproj` and the AppleUSBKeyboard plug-in source. Establish an unmodified baseline build from the exact release and compare it with the installed plug-in's metadata, architecture and undefined symbol set. Use the target release's OSObject, IOKit and USB headers and the matching compiler ABI. Preserve kernel build flags and verify the driver project accepts them before building a patch. Use Jaguar Project Builder and its toolchain if Leopard cannot build the original project correctly.

Check `file`, `otool -hv`, `otool -l`, `otool -tv` and `nm -u` output before an install. Verify a 32-bit PPC Mach-O, generic or G4-compatible CPU subtype and instructions, bundle identity, permissions, matching and load dependencies. Compare undefined symbols and C++ linkage to the original module and actual kernel/extension providers. A deployment target setting or CPU subtype alone cannot establish compatibility. Keep separate build records for Jaguar and Puma.

The standalone candidate was built on the G5. See the [rebuild and offline validation instructions](JaguarCandidate.md).
