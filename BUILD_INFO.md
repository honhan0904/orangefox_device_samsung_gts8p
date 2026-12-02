# Build information — OrangeFox v1.1

- Device: Samsung Galaxy Tab S8+ 5G, SM-X806B (`gts8p`), CSC XXV
- Base AP: `X806BXXS9CYB1` (Android 14)
- Recovery: OrangeFox R12.0 Unofficial, built from OrangeFox 12.1 sources
- Build date: 2026-12-02
- Device owner validation: boots to recovery UI; touchscreen and microSD work; `/data` decrypts using the correct lock-screen credential.
- Boot adjustment: skip transient per-boot wrapped notification key generation, which Samsung KeyMint cannot complete in recovery; retain persistent FBE DE key initialization and manual user decryption.

## Release assets

| File | Size (bytes) | MD5 | SHA-256 |
| --- | ---: | --- | --- |
| `OrangeFox-R12.0-Unofficial-gts8p.img` | 94273552 | `ca64d09ebcab8e14a8e9cfb5f9775ab0` | `37de9fb90d9efab5d6f25995fa96ad422b6adbf5a3745b19d373b46561ee7c4e` |
| `OrangeFox-R12.0-Unofficial-gts8p.tar` | 94279680 | — | `f92ffc8e54bd8d2e6f9f7ec738167279f4626af1e2dfc88127a40061fc1118d3` |
| `OrangeFox-R12.0-Unofficial-gts8p.zip` | 145473098 | `12f832fe66a6b1ebc6334f52a32451a9` | `35d0e2f4a3e0982395bd334524671c2b0bb426d60617a6884eb55c87e98ac24c` |

MD5 values come from the build's sidecar files. The Odin TAR contains `recovery.img`.

## Changelog

- Fix FBE DE key initialization so the recovery recognizes the user and exposes manual lock-screen credential decryption.
- Skip generating the transient per-boot wrapped notification key in recovery; this avoids the Samsung KeyMint failure and repeated retry delay seen during boot.
- Correct exFAT microSD detection and mounting at `/external_sd`.
- Preserve the device touch mapping confirmed by the owner.

Download the files from the [v1.1 GitHub Release](https://github.com/honhan0904/orangefox_device_samsung_gts8p/releases/tag/v1.1).

