# Port status: SM-X806B / gts8p

## Target

- Samsung Galaxy Tab S8+ 5G, model `SM-X806B`, codename `gts8p`, CSC `XXV`.
- Firmware/AP used for device-specific files: `X806BXXS9CYB1` (Android 14).
- Recovery: OrangeFox R12.0 Unofficial, built from the OrangeFox 12.1 source tree.

## Device-specific content

- Recovery kernel, DTB, recovery DTBO, kernel modules, init scripts, firmware and vendor libraries extracted from the matching Samsung AP/recovery image.
- Device-specific board/product configuration, partition fstab, touch-axis mapping and build helper.
- MicroSD is exposed as `/external_sd` from `/dev/block/mmcblk1p1` with exFAT support.

## Device validation

- The device owner confirmed OrangeFox boots to its UI and touch coordinates work correctly on the SM-X806B.
- The device owner confirmed the microSD card is visible and accessible.
- The device owner confirmed `/data` decryption succeeds with the correct lock-screen credential on the v1.1 build.
- Startup avoids generating the transient per-boot wrapped notification key, which Samsung KeyMint cannot provide in recovery. Persistent FBE DE key initialization and manual user decryption remain enabled.

See `BUILD_INFO.md` for the v1.1 build hashes and `CREDITS.md` for attribution and proprietary-file notes.

## Scope

This is an unofficial, device-specific port. It is intended for SM-X806B only and has not been tested across other firmware versions or Tab S8+ variants.

