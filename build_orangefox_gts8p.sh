#!/usr/bin/env bash
# Android's build/envsetup.sh reads unset variables during initialization, so
# do not enable Bash nounset (-u) in this wrapper.
set -Eeo pipefail

# OrangeFox build helper for the in-progress SM-X806B / gts8p port.
# Run from WSL as a normal user in a configured Android build environment.

PORT_SRC="${PORT_SRC:-/mnt/c/Users/honhan/Documents/Codex/2026-11-28/https-github-com-gts8wifi-orangefox-dev/outputs/device_samsung_gts8p}"
FOX_ROOT="${FOX_ROOT:-$HOME/fox_12.1}"
SYNC_DIR="${SYNC_DIR:-$HOME/OrangeFox_sync/sync}"

if [[ "${EUID}" -eq 0 ]]; then
    echo "Do not run this script as root. Run it as your normal WSL user." >&2
    exit 1
fi

if [[ ! -d "$PORT_SRC" ]]; then
    echo "Device tree not found at: $PORT_SRC" >&2
    echo "Set PORT_SRC to the WSL path of outputs/device_samsung_gts8p." >&2
    exit 1
fi

mkdir -p "$(dirname "$SYNC_DIR")"
if [[ ! -d "$SYNC_DIR/.git" ]]; then
    mkdir -p "$(dirname "$SYNC_DIR")"
    git clone https://gitlab.com/OrangeFox/sync.git "$SYNC_DIR"
fi

if [[ ! -f "$FOX_ROOT/build/envsetup.sh" || ! -d "$FOX_ROOT/vendor/recovery" || ! -d "$FOX_ROOT/bootable/recovery" ]]; then
    if [[ -e "$FOX_ROOT" ]] && [[ -n "$(ls -A "$FOX_ROOT" 2>/dev/null || true)" ]]; then
        if [[ ! -d "$FOX_ROOT/.repo" ]]; then
            echo "FOX_ROOT exists but is not a repo checkout: $FOX_ROOT" >&2
            echo "Choose a fresh path with FOX_ROOT=\$HOME/fox_12.1 (or another empty path)." >&2
            exit 1
        fi
    fi
    # The official legacy sync helper resolves its `patches/` directory from
    # the current working directory, not from the script's own location.
    (cd "$SYNC_DIR" && bash ./orangefox_sync.sh --branch 12.1 --path "$FOX_ROOT")
fi

DEVICE_DEST="$FOX_ROOT/device/samsung/gts8p"
if [[ -e "$DEVICE_DEST" ]]; then
    if [[ ! -f "$DEVICE_DEST/orangefox_gts8p.mk" ]]; then
        echo "Device-tree destination exists but does not look like this gts8p tree: $DEVICE_DEST" >&2
        exit 1
    fi
    echo "Updating the existing gts8p device tree at $DEVICE_DEST"
    cp -a "$PORT_SRC/." "$DEVICE_DEST/"
else
    mkdir -p "$(dirname "$DEVICE_DEST")"
    cp -a "$PORT_SRC" "$DEVICE_DEST"
fi

cd "$FOX_ROOT"
if [[ ! -f build/envsetup.sh ]]; then
    echo "OrangeFox checkout is incomplete: build/envsetup.sh is missing." >&2
    exit 1
fi

# Android 12.1 declares libminuitwrp in Android.bp, not Android.mk.
# Inject the device mapping into that module directly so the built recovery
# cannot silently omit the landscape touch transform.
MINUI_BP="$FOX_ROOT/bootable/recovery/minuitwrp/Android.bp"
if [[ ! -f "$MINUI_BP" ]]; then
    echo "TWRP libminuitwrp Android.bp not found: $MINUI_BP" >&2
    exit 1
fi
if ! grep -q 'CODEX_GTS8P_TOUCH_FLAGS' "$MINUI_BP"; then
    python3 - "$MINUI_BP" <<'PY'
from pathlib import Path
import re
import sys

path = Path(sys.argv[1])
text = path.read_text()
module = re.search(
    r'cc_library_shared\s*\{\s*name:\s*"libminuitwrp"\s*,', text
)
if not module:
    raise SystemExit(f"Could not find the libminuitwrp module in {path}")
cflags = re.search(r'\bcflags:\s*\[', text[module.end():])
if not cflags:
    raise SystemExit(f"Could not find libminuitwrp cflags in {path}")
insert_at = module.end() + cflags.end()
flags = (
    '\n        // CODEX_GTS8P_TOUCH_FLAGS\n'
    '        "-DRECOVERY_TOUCHSCREEN_SWAP_XY",\n'
    '        "-DRECOVERY_TOUCHSCREEN_FLIP_Y",\n'
    '        "-D_EVENT_LOGGING",\n'
)
text = text[:insert_at] + flags + text[insert_at:]
path.write_text(text)
PY
    echo "Injected touch-axis mapping and event tracing into $MINUI_BP."
else
    echo "gts8p touch-axis mapping is already injected into $MINUI_BP."
fi

# Soong did not apply the previous BoardConfig/module flags to the running
# recovery library. Define the mapping in the actual input translation unit.
MINUI_EVENTS="$FOX_ROOT/bootable/recovery/minuitwrp/events.cpp"
if [[ ! -f "$MINUI_EVENTS" ]]; then
    echo "TWRP input source not found: $MINUI_EVENTS" >&2
    exit 1
fi
python3 - "$MINUI_EVENTS" <<'PY'
from pathlib import Path
import sys

path = Path(sys.argv[1])
text = path.read_text()
marker = "// CODEX_GTS8P_TOUCH_SOURCE_FLAGS"
if marker not in text:
    anchor = '#include "minuitwrp/minui.h"'
    if anchor not in text:
        raise SystemExit(f"Cannot locate the minuitwrp include in {path}")
    flags = '''
// CODEX_GTS8P_TOUCH_SOURCE_FLAGS
#ifndef RECOVERY_TOUCHSCREEN_SWAP_XY
#define RECOVERY_TOUCHSCREEN_SWAP_XY
#endif
#ifndef RECOVERY_TOUCHSCREEN_FLIP_Y
#define RECOVERY_TOUCHSCREEN_FLIP_Y
#endif
#ifndef _EVENT_LOGGING
#define _EVENT_LOGGING
#endif
'''
    text = text.replace(anchor, anchor + flags, 1)
    path.write_text(text)
PY
echo "Applied the existing touchscreen axis mapping in $MINUI_EVENTS."

# Skip the slow automatic FBE user-key attempt while retaining the manual
# decrypt page. Metadata encryption is still unlocked so /data can be mounted.
python3 - "$FOX_ROOT/bootable/recovery/partition.cpp" \
    "$FOX_ROOT/bootable/recovery/partitionmanager.cpp" \
    "$FOX_ROOT/bootable/recovery/twrp.cpp" <<'PY'
from pathlib import Path
import sys

partition_cpp, manager_cpp, twrp_cpp = map(Path, sys.argv[1:])

def replace_once(path, old, new, marker):
    text = path.read_text()
    if marker in text:
        return
    if old not in text:
        raise SystemExit(f"Could not find expected auto-decrypt code in {path}")
    path.write_text(text.replace(old, new, 1))

# Keep the normal FBE setup path: Decrypt_DE() initializes and loads DE keys,
# then Parse_Users() exposes the real user so the manual credential page works.
# The slow default-password attempt is skipped below in partitionmanager.
import re
skip_block = re.compile(
    r'\tif \(TWFunc::Fox_Property_Get\("of_skip_fbe_decryption"\) == "true"\) \{\n'
    r'.*?\t\}\n',
    re.S,
)
text = partition_cpp.read_text()
text, count = skip_block.subn("", text, count=1)
if count == 0 and "manual decrypt remains available" in text:
    raise SystemExit("Unexpected FBE skip block; refusing to change recovery source")
partition_cpp.write_text(text)

old = 'if (DataManager::GetIntValue(TW_CRYPTO_PWTYPE) == 0) {'
new = '''if (DataManager::GetIntValue(TW_CRYPTO_PWTYPE) == 0 &&
\t\t\t    TWFunc::Fox_Property_Get("of_skip_fbe_decryption") != "true") {'''
replace_once(manager_cpp, old, new, 'of_skip_fbe_decryption") != "true")')

old = '} else if (DataManager::GetIntValue(TW_CRYPTO_PWTYPE) != 0) {'
new = '} else if (DataManager::GetIntValue(TW_CRYPTO_PWTYPE) != 0 || DataManager::GetIntValue(TW_IS_FBE) != 0) {'
replace_once(twrp_cpp, old, new, 'DataManager::GetIntValue(TW_IS_FBE) != 0) {')
PY
echo "Configured fast FBE startup with manual decryption available."

# Samsung's recovery KeyMint cannot convert the transient per-boot wrapped
# notification key. It is regenerated on normal Android boot and is not needed
# to expose or manually decrypt user data in recovery. Do not block startup on it.
python3 - "$FOX_ROOT/system/vold/FsCrypt.cpp" <<'PY'
from pathlib import Path
import re
import sys

path = Path(sys.argv[1])
text = path.read_text()
marker = "Skipping per-boot notification key in recovery"
if marker not in text:
    pattern = re.compile(
        r"    KeyBuffer per_boot_key;\n.*?\n    }\n\n    return true;",
        re.S,
    )
    replacement = (
        "    // Skipping per-boot notification key in recovery; Android regenerates it on normal boot.\n"
        "    LOG(INFO) << \"Skipping per-boot notification key in recovery\";\n\n"
        "    return true;"
    )
    updated, count = pattern.subn(replacement, text, count=1)
    if count != 1:
        raise SystemExit(f"Could not locate systemwide per-boot key block in {path}")
    path.write_text(updated)
print("Configured recovery to skip the unused per-boot notification key.")
PY

export FOX_BUILD_DEVICE=gts8p
export OF_FORCE_PREBUILT_KERNEL=1
if ! command -v python >/dev/null 2>&1; then
    PYTHON3_BIN="$(command -v python3 || true)"
    if [[ -z "$PYTHON3_BIN" ]]; then
        echo "Neither python nor python3 is available in WSL. Install Python 3, then rerun." >&2
        exit 1
    fi
    mkdir -p "$HOME/.local/bin"
    ln -sf "$PYTHON3_BIN" "$HOME/.local/bin/python"
    export PATH="$HOME/.local/bin:$PATH"
    echo "Using python3 as the user-local 'python' command: $PYTHON3_BIN"
fi

# Use the classic single-outline battery icon by default. The OrangeFox R12
# Android-style icon is rendered as separated blocks on this panel.
BATTERY_VARS="$FOX_ROOT/gui/theme/portrait_hdpi/resources/vars.xml"
if [[ -f "$BATTERY_VARS" ]]; then
    python3 - "$BATTERY_VARS" <<'PY'
from pathlib import Path
import re
import sys

path = Path(sys.argv[1])
text = path.read_text()
updated, count = re.subn(
    r'(<variable\s+name="style_battery"\s+value=")2("[^>]*/>)',
    r'\g<1>0\g<2>',
    text,
    count=1,
)
if count:
    path.write_text(updated)
    print("Set the default battery icon to the classic outline.")
elif re.search(r'<variable\s+name="style_battery"\s+value="0"', text):
    print("Classic outline battery icon is already the default.")
else:
    raise SystemExit(f"Could not set the default battery icon in {path}")
PY
else
    echo "OrangeFox theme settings not found; skipping the battery icon default." >&2
fi

set +e
source build/envsetup.sh
ENVSETUP_STATUS=$?
set -e
if ! declare -F lunch >/dev/null; then
    echo "Android build/envsetup.sh did not define the lunch function (status $ENVSETUP_STATUS)." >&2
    exit 1
fi
if [[ "$ENVSETUP_STATUS" -ne 0 ]]; then
    echo "envsetup.sh returned status $ENVSETUP_STATUS, but lunch is available; continuing."
fi
lunch orangefox_gts8p-userdebug

mkdir -p out/logs
set -o pipefail
mka recoveryimage 2>&1 | tee "out/logs/gts8p-recovery-build.log"

PRODUCT_OUT="$FOX_ROOT/out/target/product/gts8p"
RECOVERY_LIB="$(find "$PRODUCT_OUT/recovery" -name libminuitwrp.so -print -quit 2>/dev/null || true)"
SYSTEM_LIB="$PRODUCT_OUT/system/lib64/libminuitwrp.so"
if [[ ! -f "$SYSTEM_LIB" ]]; then
    echo "Built system libminuitwrp.so not found: $SYSTEM_LIB" >&2
    exit 1
fi
if ! grep -aFq 'EV: x:' "$SYSTEM_LIB"; then
    echo "Compiled system libminuitwrp.so lacks the event trace; Android.bp cflags did not reach the module." >&2
    echo "Refusing to publish this image. Library checked: $SYSTEM_LIB" >&2
    exit 1
fi
if [[ -z "$RECOVERY_LIB" ]]; then
    echo "The recovery ramdisk has no libminuitwrp.so: $PRODUCT_OUT/recovery" >&2
    exit 1
fi
if ! grep -aFq 'EV: x:' "$RECOVERY_LIB"; then
    echo "The recovery ramdisk contains a stale libminuitwrp.so; syncing the verified system library."
    cp -f "$SYSTEM_LIB" "$RECOVERY_LIB"
    touch "$RECOVERY_LIB"
    rm -f "$PRODUCT_OUT/OrangeFox-R12.0-Unofficial-gts8p.img"
    mka recoveryimage 2>&1 | tee -a "out/logs/gts8p-recovery-build.log"
    RECOVERY_LIB="$(find "$PRODUCT_OUT/recovery" -name libminuitwrp.so -print -quit 2>/dev/null || true)"
fi
if [[ -z "$RECOVERY_LIB" ]] || ! grep -aFq 'EV: x:' "$RECOVERY_LIB"; then
    echo "The packaged recovery library still lacks the event trace; refusing to publish this image." >&2
    exit 1
fi
echo "Verified touch mapping and event tracing in $RECOVERY_LIB."
IMAGE="$PRODUCT_OUT/OrangeFox-R12.0-Unofficial-gts8p.img"
ZIP="$PRODUCT_OUT/OrangeFox-R12.0-Unofficial-gts8p.zip"
if [[ -f "$IMAGE" ]]; then
    ARTIFACT_DIR="${ARTIFACT_DIR:-$PORT_SRC/../build_gts8p}"
    mkdir -p "$ARTIFACT_DIR"
    cp -f "$IMAGE" "$ARTIFACT_DIR/"
    [[ ! -f "$IMAGE.md5" ]] || cp -f "$IMAGE.md5" "$ARTIFACT_DIR/"
    [[ ! -f "$ZIP" ]] || cp -f "$ZIP" "$ARTIFACT_DIR/"
    [[ ! -f "$ZIP.md5" ]] || cp -f "$ZIP.md5" "$ARTIFACT_DIR/"
    ODIN_STAGE="$FOX_ROOT/out/odin-gts8p"
    mkdir -p "$ODIN_STAGE"
    cp --sparse=never -f "$IMAGE" "$ODIN_STAGE/recovery.img"
    tar -H ustar -C "$ODIN_STAGE" -cf "$ARTIFACT_DIR/OrangeFox-R12.0-Unofficial-gts8p.tar" recovery.img
    echo
    echo "Build image: $IMAGE"
    echo "Odin TAR:    $ARTIFACT_DIR/OrangeFox-R12.0-Unofficial-gts8p.tar"
    echo "Copied files: $ARTIFACT_DIR"
    echo "Build log:    $FOX_ROOT/out/logs/gts8p-recovery-build.log"
else
    echo "Build command finished, but the expected image was not found at: $IMAGE" >&2
    echo "Check the full build log above." >&2
    exit 1
fi

echo "This is an untested port. Do not flash it until it has been reviewed and boot-tested."

