#
# SPDX-FileCopyrightText: The LineageOS Project
# SPDX-License-Identifier: Apache-2.0
#

# Inherit from those products. Most specific first.
$(call inherit-product, $(SRC_TARGET_DIR)/product/core_64_bit_only.mk)
$(call inherit-product, $(SRC_TARGET_DIR)/product/full_base_telephony.mk)

# Inherit some common Lineage stuff.
$(call inherit-product, vendor/lineage/config/common_full_phone.mk)

# Inherit from device
$(call inherit-product, device/xiaomi/mi89xx-mainline/tissot_mainline/device.mk)

PRODUCT_NAME := lineage_tissot_mainline
PRODUCT_DEVICE := tissot_mainline
PRODUCT_BRAND := Xiaomi
PRODUCT_MANUFACTURER := Xiaomi
PRODUCT_MODEL := Mi A1

# Build fingerprint of the stock ROM and the names that go with it, as on the
# other LineageOS builds for tissot. ro.lineage.device stays tissot_mainline.
PRODUCT_SYSTEM_DEVICE := tissot
PRODUCT_SYSTEM_NAME := lineage_tissot
PRODUCT_GMS_CLIENTID_BASE := android-xiaomi

PRODUCT_BUILD_PROP_OVERRIDES += \
    BuildDesc="tissot-user 8.0.0 OPR1.170623.026 8.1.10 release-keys" \
    BuildFlavor=lineage_tissot-userdebug \
    DeviceName=tissot \
    DeviceProduct=lineage_tissot \
    BuildFingerprint=xiaomi/tissot/tissot_sprout:8.0.0/OPR1.170623.026/8.1.10:user/release-keys
