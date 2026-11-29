# Release notes

## Jaguar 0.1.3

- Tag `jaguar-v0.1.3`
- Mac OS X 10.2 build 6C115, PowerPC
- Asset `LegacyHID-Jaguar-6C115-0.1.3.tar.gz`
- SHA-256 `bb5cb4f7560ffe284d6cd037fd4da0933dae288a0033eb58cf546b3939631773`

The Power Mac G4 Cube booted with the bundle installed. The driver loaded automatically, typed in TextEdit and reloaded after a disconnect long enough for Jaguar to unload the module. Earlier Jaguar builds were withdrawn after loader or startup failures. [Jaguar test record](JaguarPermanentInstall.md#automatic-reload-after-a-long-disconnect).

## Puma 0.1.0

- Tag `puma-v0.1.0`
- Mac OS X 10.1 build 5G64, PowerPC
- Asset `LegacyHID-Puma-5G64-0.1.0.tar.gz`
- SHA-256 `6d6334ba63a80d5187fab98cd3da641d438a1f11ac8453d023f411d6ba5d67c3`

The Power Mac G4 Cube booted with the bundle installed. The driver loaded automatically and typed in TextEdit. Temporary detach and reconnect passed. Automatic reload after a full unload of the installed Puma module remains unverified. [Puma test record](PumaPermanentInstall.md#first-boot-after-installation).

Each archive contains the tested KEXT, its no-load branch verification report and the Apple keymap license. The build instructions and corresponding driver source are in this repository.
