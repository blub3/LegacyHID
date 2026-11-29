# Deployment and recovery plan

A deployment procedure depends on the selected implementation, the exact Cube OS build, and the path and version of the affected bundle. Before any approved install, identify the startup volume, verify the on-disk original and its loaded versions, and back up the complete affected bundle and any touched cache or configuration. Use a metadata-preserving copy and verify a second manifest of paths, modes, owners, symlinks and content hashes against the source. Store the backup off the target volume and record its verified restore location.

Test that the alternate operating system boots and mounts the target volume, and make sure it accepts input from a separate keyboard. Prefer a temporary load only when the target's loader and matching rules allow it without unloading an active USB driver. Obtain explicit approval for critical USB unloads, system extension replacement or reboot.

If USB fails or the target fails to boot, boot the alternate OS using the known-good keyboard, mount the target startup volume, and restore the verified backup to the recorded path on that volume with ownership and modes preserved. An approved deployment plan must specify the exact cache action for the installed OS and bundle. Verify the restored files from the alternate OS before returning to the target, then verify that its original driver attaches to the known-good devices. An automated deployment and rollback pair will be derived from those measured paths, versions and tools.

For the Cube-specific permanent installation and Tiger recovery procedure, see [Jaguar permanent install plan](JaguarPermanentInstall.md).

For Puma build 5G64, see the [Puma permanent installation and recovery plan](PumaPermanentInstall.md).
