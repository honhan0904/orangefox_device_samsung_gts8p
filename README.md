# OrangeFox Recovery for Samsung Galaxy Tab S8+ 5G

Unofficial recovery/device-tree port for the Samsung Galaxy Tab S8+ 5G, model **SM-X806B**, codename **`gts8p`**, CSC **XXV**.

## v1.0 release

- OrangeFox Recovery R12.0, built from the OrangeFox 12.1 source tree.
- Target firmware used for device files: `X806BXXS9CYB1` (Android 14).
- Release assets: Odin TAR, raw recovery image, and recovery ZIP are attached to [GitHub Release v1.0](https://github.com/honhan0904/orangefox_device_samsung_gts8p/releases/tag/v1.0).
- Build artifact checksums and validation notes: [BUILD_INFO.md](BUILD_INFO.md).

This is an unofficial, device-specific port. The recovery has entered its UI on the author's tablet and the touchscreen mapping was confirmed by the author. The v1.0 image's cosmetic changes have not been independently validated on other devices. Data decryption is a known limitation; do not assume `/data` can be decrypted in recovery.

## Build

Use a configured Linux/WSL OrangeFox 12.1 build environment. Clone this tree to `device/samsung/gts8p` inside the OrangeFox source checkout, then run the build helper from WSL:

```bash
bash /path/to/device_samsung_gts8p/build_orangefox_gts8p.sh
```

The helper defaults to `$HOME/fox_12.1` for the source checkout and to the author's Windows workspace for `PORT_SRC`. Set `PORT_SRC`, `FOX_ROOT`, and `ARTIFACT_DIR` in WSL when using different paths. It creates the recovery image and Odin TAR in the artifact directory.

## Credits

See [CREDITS.md](CREDITS.md) for the source tree, framework, and device-file attributions.
