# OrangeFox Recovery for Samsung Galaxy Tab S8+ 5G

**Device:** Samsung Galaxy Tab S8+ 5G · **Model:** `SM-X806B` · **Codename:** `gts8p` · **CSC:** `XXV`

> [!WARNING]
> This is an unofficial port for **SM-X806B only**. Do not flash it on the SM-X800, SM-X806N, SM-X808U, or any other device. The bootloader must be unlocked. Flashing an image for the wrong model may prevent the device from booting. Unlocking the bootloader may erase data and affect Knox warranty status.

## At a glance

| Item | Details |
|---|---|
| Recovery | OrangeFox R12.0 Unofficial |
| Source base | OrangeFox 12.1 · Android 16.1 recovery tree |
| Firmware used for device files | `X806BXXS9CYB1` · Android 14 |
| Kernel / DTB / DTBO / modules | Extracted from SM-X806B stock firmware |
| Touchscreen | Confirmed working on the SM-X806B |
| MicroSD card | Detected and accessible |
| `/data` decryption | Device owner confirmed successful decryption with the lock-screen credential on v1.1 |

This device tree started from the gts8wifi tree and was adapted for the Galaxy Tab S8+ 5G. See [credits and component sources](CREDITS.md), [build information and checksums](BUILD_INFO.md), and [port status](PORT_STATUS.md).

## Download

The recovery artifacts are:

- `OrangeFox-R12.0-Unofficial-gts8p.tar` — Odin package for Windows.
- `OrangeFox-R12.0-Unofficial-gts8p.img` — raw recovery image; use only with a device-specific method confirmed for this model.
- `OrangeFox-R12.0-Unofficial-gts8p.zip` — install or update from a compatible recovery.

Download the files from the [OrangeFox v1.1 release](https://github.com/honhan0904/orangefox_device_samsung_gts8p/releases/tag/v1.1) and verify their checksums in [BUILD_INFO.md](BUILD_INFO.md) before flashing.

## v1.1 changes

- Fixed FBE DE key initialization so recovery recognizes the user and can decrypt `/data` with the lock-screen credential.
- Skipped creation of the transient wrapped `per-boot` key, which Samsung KeyMint does not support in recovery. This reduces boot delay while keeping manual decryption available.
- Fixed exFAT microSD detection and mounting from `/dev/block/mmcblk1p1`.
- Preserved the touchscreen mapping confirmed to work on the device.

## Build from source

### Requirements

- Ubuntu on WSL2 or Linux, with the usual Android build dependencies and `git` installed.
- Enough free disk space for the Android/OrangeFox source tree and build output.
- The helper syncs OrangeFox 12.1 into `FOX_ROOT` if the source tree is not already present.

### Build steps

From WSL/Linux, clone the device tree and run the helper:

```bash
git clone --branch main https://github.com/honhan0904/orangefox_device_samsung_gts8p.git "$HOME/device_samsung_gts8p"

PORT_SRC="$HOME/device_samsung_gts8p" \
FOX_ROOT="$HOME/fox_12.1" \
ARTIFACT_DIR="$HOME/build_gts8p" \
bash "$HOME/device_samsung_gts8p/build_orangefox_gts8p.sh"
```

`FOX_ROOT` is the OrangeFox source directory, `PORT_SRC` is the device tree, and `ARTIFACT_DIR` is where the completed artifacts are copied. Change these values if you use different paths. The helper selects `orangefox_gts8p-userdebug`, runs `mka recoveryimage`, checks the input library before packaging, and creates an Odin TAR containing `recovery.img`.

The helper creates these files in `$ARTIFACT_DIR`:

```text
OrangeFox-R12.0-Unofficial-gts8p.img
OrangeFox-R12.0-Unofficial-gts8p.tar
OrangeFox-R12.0-Unofficial-gts8p.zip
```

The build log is at `$FOX_ROOT/out/logs/gts8p-recovery-build.log`. If the script fails, keep the complete log; do not flash an older artifact expecting it to contain the latest changes.

## Flash with Odin (Windows)

Use this method for the `.tar` file. OrangeFox generally recommends installing a ZIP from recovery or using the device-specific flashing method. **Do not load the ZIP in Odin or run `fastboot flash` on the ZIP.** See the [OrangeFox installation guide](https://wiki.orangefox.tech/guides/installing_orangefox).

1. Confirm the model is `SM-X806B` under **Settings → About tablet**. Back up important data. The device owner confirmed that v1.1 decrypts `/data`; enter the correct lock-screen PIN or password if recovery asks for it.
2. Power off the tablet. Open Odin on Windows and connect the tablet in Download Mode: hold **Volume Up + Volume Down** while connecting the USB cable to the PC, then confirm the Download Mode screen.
3. In Odin, load `OrangeFox-R12.0-Unofficial-gts8p.tar` in the **AP** slot. Do not load the `.img` or `.zip` in AP. Leave other partition options at their defaults and do not enable **Re-Partition**.
4. Click **Start** and wait for Odin to show **PASS**. As soon as the screen turns off for reboot, hold **Volume Up + Side/Power** until OrangeFox appears. If the tablet remains in Download Mode because Auto Reboot was disabled, hold **Volume Down + Side/Power** until the screen turns off, then switch to **Volume Up + Side/Power**. Avoid allowing Android to boot normally before the first recovery boot, because stock software may restore the stock recovery.
5. Once OrangeFox starts, check the touchscreen and basic functions. Do not format or wipe data to troubleshoot decryption.

Menu labels and key timing may vary with Odin and bootloader versions. The Tab S8 recovery key combination is **Volume Up + Power/Side**. See also [Samsung support](https://www.samsung.com/uk/support/mobile-devices/how-do-i-perform-factory-reset-on-my-mobile-device/).

## Install the ZIP from recovery

If OrangeFox or a compatible TWRP recovery is already installed, copy `OrangeFox-R12.0-Unofficial-gts8p.zip` to the tablet, choose **Install**, select the ZIP, and swipe to confirm. Use the ZIP only on `SM-X806B`. Do not install it with Odin or fastboot. OrangeFox's guide installs ZIP files from recovery and does not require DFE/Multi Disabler just to install OrangeFox.

## Known limitations

- `/data` decryption was confirmed by the owner on their SM-X806B; behavior may vary with firmware and device configuration.
- This build targets one specific device and has not been widely tested. Keep the matching stock firmware available in case recovery is needed.
- Do not use images for other models, repartition the device, or flash the ZIP through Odin/fastboot.

## Documentation

- [Build information and checksums](BUILD_INFO.md)
- [Port status](PORT_STATUS.md)
- [Credits and component sources](CREDITS.md)
- [OrangeFox installation guide](https://wiki.orangefox.tech/guides/installing_orangefox)

