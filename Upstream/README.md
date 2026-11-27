# Apple source releases

The rows below come from Apple's release manifests. Identify the installed build with `sw_vers` and `uname -v`, then compare the installed bundle versions and dependencies with the matching manifest and project settings. The rows are release references pending measurement on the Cube.

| Apple manifest | IOUSBFamily | IOHIDFamily | XNU |
| --- | --- | --- | --- |
| [10.1](https://github.com/apple-oss-distributions/distribution-macOS/blob/mac-os-x-101/release.json) | Unlisted | 8.3 | 201 |
| [10.1.5](https://github.com/apple-oss-distributions/distribution-macOS/blob/mac-os-x-1015/release.json) | Unlisted | 8.3 | 201.42.3 |
| [10.2](https://github.com/apple-oss-distributions/distribution-macOS/blob/mac-os-x-102/release.json) | 190.4.1 | 33 | 344 |
| [10.2.8](https://github.com/apple-oss-distributions/distribution-macOS/blob/mac-os-x-1028/release.json) | 203.4.7 | 34.12 | 344.49 |
| [10.3](https://github.com/apple-oss-distributions/distribution-macOS/blob/mac-os-x-103/release.json) | 205.3.5 | 86 | 517 |
| [10.3.9](https://github.com/apple-oss-distributions/distribution-macOS/blob/mac-os-x-1039/release.json) | 217.4.4 | 86.26 | 517.12.7 |
| [10.4](https://github.com/apple-oss-distributions/distribution-macOS/blob/mac-os-x-104/release.json) | 220.4.10 | 164 | 792 |
| [10.4.11 PPC](https://github.com/apple-oss-distributions/distribution-macOS/blob/mac-os-x-10411ppc/release.json) | 281.4.1 | 185.38 | 792.24.17 |

Apple publishes [IOUSBFamily](https://github.com/apple-oss-distributions/IOUSBFamily), [IOHIDFamily](https://github.com/apple-oss-distributions/IOHIDFamily) and [XNU](https://github.com/apple-oss-distributions/xnu). Tags use the package name and release number joined by a hyphen. Historical USB transport source for Puma is still needed. Any future vendored source must retain upstream notices and license terms.

The Jaguar candidate adapts the default keymap and USB-to-ADB table from AppleUSBKeyboard in [IOUSBFamily-190.4.1](https://github.com/apple-oss-distributions/IOUSBFamily/tree/IOUSBFamily-190.4.1/AppleUSBKeyboard). Their original notices are in `Sources/Jaguar/AppleKeymap.inc`. The copied fragments retain their [APSL 1.2 license](Licenses/APSL-1.2.txt). The separately staged XNU-344 source contains the C++ module wrappers and its [APSL 1.1 license](Licenses/APSL-1.1.txt).
