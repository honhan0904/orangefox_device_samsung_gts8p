# Port status: SM-X806B / gts8p

## Target

- Model: SM-X806B; codename: `gts8p`; CSC: XXV.
- Target AP: `X806BXXS9CYB1` (Android 14).
- Recovery: OrangeFox R12.0 Unofficial built from OrangeFox 12.1 sources.

## Device-specific content

- Recovery kernel, DTB, embedded recovery DTBO, separate DTBO prebuilt, recovery init scripts, kernel modules, firmware and vendor libraries from the target Samsung AP/recovery image.
- Device-specific board configuration, product files, fstab, recovery settings, input mapping, and build helper.

## Validation and known issues

- The author confirmed a previous build enters the recovery UI and touch coordinates map correctly.
- v1.0 build artifacts were generated and packaged; hashes are recorded in `BUILD_INFO.md`.
- The new battery-icon default and theme presentation have not been independently re-tested on-device after this build.
- `/data` decryption with the Android lock-screen password did not work during testing.

See `CREDITS.md` for attribution and proprietary-file notes.
