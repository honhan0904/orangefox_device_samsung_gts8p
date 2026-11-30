#
# Copyright (C) 2025 The Android Open Source Project
# Copyright (C) 2025 SebaUbuntu's TWRP device tree generator
#
# SPDX-License-Identifier: Apache-2.0
#

# OrangeFox can otherwise remain at the splash while trying to detect the
# Keymaster service used by this recovery. The recovery init scripts include
# the 4.1/QTI service set for this target.
export OF_DEFAULT_KEYMASTER_VERSION=4.1

# Replace the edge-sensitive swipe-up lock screen with a tap-to-unlock button.
export OF_USE_LOCKSCREEN_BUTTON=1

# Preserve the user's navbar choice and other GUI settings across recovery
# reboots, including when Android FBE decryption has not completed. OrangeFox
# stores these in /data/recovery/Fox; a data format/factory reset clears them.
export FOX_USE_DATA_RECOVERY_FOR_SETTINGS=1
export FOX_ALLOW_EARLY_SETTINGS_LOAD=1

__gts8p_apply_patch() {
    local repo="$1" patch="$2"
    [ -f "$patch" ] || { echo "gts8p: missing patch $patch"; return 0; }
    # Android repo-managed projects usually store .git as a file, not a folder.
    [ -e "$repo/.git" ] || return 0
    # Already applied (reverse applies cleanly) -> nothing to do.
    if git -C "$repo" apply --reverse --check "$patch" >/dev/null 2>&1; then
        return 0
    fi
    # Applies cleanly against pristine -> apply it.
    if git -C "$repo" apply --check "$patch" >/dev/null 2>&1; then
        git -C "$repo" apply "$patch" && echo "gts8p: applied $(basename "$patch") to $repo"
    else
        echo "gts8p: WARNING: could not apply $(basename "$patch") to $repo (already partially applied or upstream context changed)"
    fi
}

__gts8p_apply_patches() {
    local top patchdir
    top="$(gettop 2>/dev/null)"
    [ -z "$top" ] && top="$ANDROID_BUILD_TOP"
    [ -z "$top" ] && return 0
    patchdir="$top/device/samsung/gts8p/patches"
    [ -d "$patchdir" ] || return 0
    __gts8p_apply_patch "$top/system/vold" "$patchdir/0001-vold-gts8wifi-fbe-weaver.patch"
}

__gts8p_apply_patches
