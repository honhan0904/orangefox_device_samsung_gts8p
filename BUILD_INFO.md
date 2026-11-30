# Build information — v1.0

- Device: Samsung Galaxy Tab S8+ 5G, SM-X806B (`gts8p`), CSC XXV
- Base firmware/AP: `X806BXXS9CYB1`, Android 14
- Recovery: OrangeFox R12.0 Unofficial, built with OrangeFox 12.1 sources
- Build artifact timestamp: 2026-11-29 21:59 (Asia/Saigon)
- Boot/UI status: the author previously confirmed the recovery boots to its UI and the touch mapping works. The v1.0 cosmetic defaults should be treated as device-specific and not independently validated after this build.
- Known limitation: `/data` decryption was not working with the device's lock-screen password during port testing.

## Release assets

| File | MD5 | SHA-256 |
| --- | --- | --- |
| `OrangeFox-R12.0-Unofficial-gts8p.img` | `4677c0ce1ff1c7e92497c41e5082cbf1` | `20dc1de5f5f594facee370425d7b346d6a8642e139a970f95fd676867c4e4370` |
| `OrangeFox-R12.0-Unofficial-gts8p.tar` | — | `2f9734a33318beccac9a2bbe247bfc0a522641e4f830e91ef571efe05596ac0e` |
| `OrangeFox-R12.0-Unofficial-gts8p.zip` | `decc585e3fdc735411e20d7d218869f9` | — |

The raw image and ZIP MD5 values were recomputed and matched their sidecar files. The Odin TAR was inspected and contains `recovery.img`.
