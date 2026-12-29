#
# SPDX-FileCopyrightText: The LineageOS Project
# SPDX-License-Identifier: Apache-2.0
#

# Inherit from parent
include device/xiaomi/mi89xx-mainline/BoardConfig.mk

# A/B
AB_OTA_PARTITIONS := \
    boot \
    product \
    system \
    system_ext \
    vendor

# Boot parameters
BOARD_KERNEL_CMDLINE += \
    androidboot.hardware=tissot

# The kernel waits for each message to be sent to a serial console, which costs
# many seconds during boot. The messages are still in dmesg and pstore.
BOARD_KERNEL_CMDLINE := $(filter-out console=ttyMSM%,$(BOARD_KERNEL_CMDLINE))

# Bootloader
TARGET_LK2ND_MAKE_FLAGS += ANDROID_USES_RECOVERY_AS_BOOT=1

# Display
TARGET_SCREEN_DENSITY := 400

# Kernel
TARGET_DTB_LIST_WILDCARD := qcom/msm8953-xiaomi-tissot

TARGET_KERNEL_CONFIG_EXT := \
    $(DEVICE_PATH)/mi8953_a/kconfigs/config-postmarketos-qcom-msm8953.aarch64 \
    $(DEVICE_PATH)/mi8953_a/kconfigs/basic.config \
    kernel/mainline/configs/fragments/android-base-pre/common.config \
    kernel/mainline/configs/fragments/android-base-pre/arm64.config \
    kernel/configs/b/android-6.12/android-base.config \
    kernel/mainline/configs/fragments/android-base-conditional/CONFIG_ARM64-y.config \
    kernel/mainline/configs/fragments/common.config \
    kernel/mainline/configs/fragments/y/fbcon.config \
    kernel/mainline/configs/fragments/n/disable-clang-hardening-features.config \
    kernel/mainline/configs/fragments/n/faster-build-time.config \
    $(TARGET_DEVICE_PATH)/kconfigs/memory.config \
    $(TARGET_DEVICE_PATH)/kconfigs/performance.config
TARGET_KERNEL_SOURCE ?= kernel/mainline/msm8953-mainline
# From ACK android17-6.18 gki/aarch64/afdo (7b700d27f15e)
TARGET_KERNEL_CLANG_AUTOFDO_PROFILE := $(TARGET_DEVICE_PATH)/afdo/kernel.afdo

# Kernel modules
BOARD_RECOVERY_RAMDISK_KERNEL_MODULES_LOAD := \
    $(strip $(shell cat $(TARGET_DEVICE_PATH)/modprobe/mainline/modules.load.panel)) \
    $(strip $(shell cat $(DEVICE_PATH)/mi8953_a/modprobe/mainline/modules.load.basic)) \
    $(strip $(shell cat $(DEVICE_PATH)/mi8953_a/modprobe/mainline/modules.load.drm)) \
    $(strip $(shell cat $(DEVICE_PATH)/mi8953_a/modprobe/mainline/modules.load.touchscreen))
# ledtrig-timer: lets the light HAL blink the notification LED
BOARD_VENDOR_KERNEL_MODULES_LOAD := \
    $(BOARD_RECOVERY_RAMDISK_KERNEL_MODULES_LOAD) \
    ledtrig-timer.ko
RECOVERY_KERNEL_MODULES := \
    $(BOARD_RECOVERY_RAMDISK_KERNEL_MODULES_LOAD)
TARGET_AUTO_COLLECT_KERNEL_MODULE_DEPS := true

# OTA
TARGET_OTA_ASSERT_DEVICE := tissot,tissot_mainline

# Partitions
BOARD_BOOTIMAGE_PARTITION_SIZE := 67108864
BOARD_SUPER_PARTITION_SIZE := 6504316928 # 12703744 sectors, 6203 MiB
BOARD_SUPER_PARTITION_GROUPS := xiaomi_dynamic_partitions
# Virtual A/B keeps one real slot in super, so the group may take all of
# super except the LP metadata (3 slots x 64 KiB, x2 copies, plus geometry
# and the 4 KiB reserved area): leave 4 MiB.
BOARD_XIAOMI_DYNAMIC_PARTITIONS_SIZE := 6500122624 # super - 4 MiB
BOARD_XIAOMI_DYNAMIC_PARTITIONS_PARTITION_LIST := \
    product \
    system \
    system_ext \
    vendor

# Build super.img (sparse) next to the other images, for the first flash
# after repartitioning and for lpdump checks.
BOARD_BUILD_SUPER_IMAGE_BY_DEFAULT := true

BOARD_PRODUCTIMAGE_FILE_SYSTEM_TYPE := ext4
BOARD_SYSTEMIMAGE_FILE_SYSTEM_TYPE := ext4

# Leave room in the logical images for GApps flashed afterwards, with
# LineageOS's common sizes (90 MiB in system and system_ext, where
# MindTheGapps puts its framework apps and addon.d). Product keeps the
# 1.5 GiB this device has used so far, above the common 1.1 GiB for
# Virtual A/B. Don't share duplicate ext4 blocks: that makes the image
# read-only to recovery and to flashed packages.
BOARD_PRODUCTIMAGE_PARTITION_RESERVED_SIZE := 1610612736
include vendor/lineage/config/BoardConfigReservedSize.mk
BOARD_EXT4_SHARE_DUP_BLOCKS := false
BOARD_SYSTEM_EXTIMAGE_FILE_SYSTEM_TYPE := ext4
BOARD_VENDORIMAGE_FILE_SYSTEM_TYPE := ext4

TARGET_COPY_OUT_PRODUCT := product
TARGET_COPY_OUT_SYSTEM_EXT := system_ext
TARGET_COPY_OUT_VENDOR := vendor

BOARD_USES_METADATA_PARTITION := true

# Properties
TARGET_ODM_PROP += $(TARGET_DEVICE_PATH)/properties/odm.prop

# Recovery
BOARD_USES_RECOVERY_AS_BOOT := true
TARGET_NO_RECOVERY := true
TARGET_RECOVERY_FSTAB := $(TARGET_DEVICE_PATH)/fstab/fstab.tissot

# SELinux
BOARD_ODM_SEPOLICY_DIRS += \
    $(DEVICE_PATH)/tissot_mainline/sepolicy/odm
