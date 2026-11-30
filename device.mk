#
# Copyright (C) 2025 The Android Open Source Project
# Copyright (C) 2025 SebaUbuntu's TWRP device tree generator
#
# SPDX-License-Identifier: Apache-2.0
#

LOCAL_PATH := device/samsung/gts8p

# Optional host key for reading recovery logs when the UI is unavailable.
# Copy the public contents of adbkey.pub to this file before a diagnostic build.
ifneq ($(wildcard $(LOCAL_PATH)/adb_keys),)
PRODUCT_ADB_KEYS += $(LOCAL_PATH)/adb_keys
endif

# Charger
PRODUCT_PACKAGES += \
    charger_res_images

# Dynamic partitions
PRODUCT_USE_DYNAMIC_PARTITIONS := true

# fastbootd
PRODUCT_PACKAGES += \
    android.hardware.fastboot@1.0-impl-mock \
    fastbootd
