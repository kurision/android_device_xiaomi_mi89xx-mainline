#
# SPDX-FileCopyrightText: The LineageOS Project
# SPDX-License-Identifier: Apache-2.0
#

TARGET_DEVICE_PATH := device/xiaomi/mi89xx-mainline/tissot_mainline

# Thermal
TARGET_THERMAL_HAL := linaro-libpm
PRODUCT_COPY_FILES += \
    $(TARGET_DEVICE_PATH)/configs/thermal.json:$(TARGET_COPY_OUT_VENDOR)/etc/thermal.json

TARGET_SUPPORTS_SUSPEND := true

# Power
TARGET_POWER_HAL := perfmgr-lineage
PRODUCT_PACKAGES += \
    TissotApertureOverlay \
    TissotAutoBrightnessOverlay \
    TissotDoubleTapOverlay \
    TissotHapticsOverlay \
    TissotPowerProfileOverlay \
    TissotWallpaperOverlay

# Dexpreopt: compile apps in the ROM instead of only verifying them
PRODUCT_DEX_PREOPT_DEFAULT_COMPILER_FILTER := speed

# Media (Venus hardware codecs)
TARGET_MEDIA_C2_HAL := v4l2_codec2
TARGET_V4L2_CODEC2_USE_EXAMPLE_CONFIGURATION := false
PRODUCT_COPY_FILES += \
    $(TARGET_DEVICE_PATH)/configs/media_codecs_c2.xml:$(TARGET_COPY_OUT_VENDOR)/etc/media_codecs_c2.xml \
    $(TARGET_DEVICE_PATH)/configs/media_profiles.xml:$(TARGET_COPY_OUT_ODM)/etc/media_profiles_V1_0.xml

PRODUCT_VENDOR_PROPERTIES += \
    debug.stagefright.c2-poolmask=0xf50000 \
    ro.vendor.v4l2_codec2.decode_concurrent_instances=8 \
    ro.vendor.v4l2_codec2.decoder.supported.h264=true \
    ro.vendor.v4l2_codec2.decoder.supported.hevc=true \
    ro.vendor.v4l2_codec2.decoder.supported.vp8=true \
    ro.vendor.v4l2_codec2.decoder.supported.vp9=true \
    ro.vendor.v4l2_codec2.encode_concurrent_instances=4 \
    ro.vendor.v4l2_codec2.encoder.supported.h264=true \
    ro.vendor.v4l2_codec2.encoder.supported.hevc=true \
    ro.vendor.v4l2_codec2.encoder.supported.vp8=true

# Inherit from parent
$(call inherit-product, device/xiaomi/mi89xx-mainline/device.mk)

# A/B
AB_OTA_POSTINSTALL_CONFIG += \
    FILESYSTEM_TYPE_system=ext4

AB_OTA_UPDATER := true

# Dynamic partitions (launch-style super, not retrofit)
PRODUCT_USE_DYNAMIC_PARTITIONS := true

# Lineage addon.d needs writable kernel dm-snapshot targets in postinstall.
# vabc_features.mk selects snapuserd even with compression set to none.
$(call inherit-product, $(SRC_TARGET_DIR)/product/virtual_ab_ota/launch.mk)

PRODUCT_PACKAGES += android.hardware.fastboot-service.example_recovery

# AAPT
PRODUCT_AAPT_PREF_CONFIG := xxhdpi

# Audio
TARGET_AUDIO_MAINLINE_UCM_PROFILES := xiaomi-tissot

# Bluetooth
PRODUCT_PACKAGES += android.hardware.bluetooth_le.prebuilt.xml
PRODUCT_VENDOR_PROPERTIES += bluetooth.le.disable_apcf_extended_features=0

# Camera
PRODUCT_PACKAGES += android.hardware.camera.flash-autofocus.prebuilt.xml

# Adreno 506 has no EXT_multisampled_render_to_texture in Mesa, so a 4x MSAA
# window costs a full multisampled render and resolve per frame. Do not offer
# such configs: Flutter Impeller then falls back to one sample.
PRODUCT_VENDOR_PROPERTIES += vendor.mesa.egl.max.samples=0
# The same for off-screen layers: Impeller uses 4x ones when this is 4 or more.
PRODUCT_VENDOR_PROPERTIES += vendor.mesa.gles.max.samples=1

# Submit GPU work from a thread in the driver, so GL threads of a process do
# not wait for each other's submit ioctl.
PRODUCT_VENDOR_PROPERTIES += vendor.mesa.msm.threaded_submit=1

# Vulkan for the apps that ask for it, see vulkan/README.md. The screen and the
# apps drawn by Android stay on OpenGL.
PRODUCT_PACKAGES += vulkan.freedreno
PRODUCT_COPY_FILES += \
    frameworks/native/data/etc/android.hardware.vulkan.level-0.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.vulkan.level.xml \
    frameworks/native/data/etc/android.hardware.vulkan.version-1_1.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.vulkan.version.xml
PRODUCT_VENDOR_PROPERTIES += \
    debug.renderengine.backend=skiaglthreaded \
    ro.hardware.vulkan=freedreno
TARGET_USES_VULKAN := false

# Compile apps in the background on two cores only: on all eight, the screen
# drops frames while it runs.
PRODUCT_SYSTEM_PROPERTIES += \
    dalvik.vm.background-dex2oat-cpu-set=0,1 \
    dalvik.vm.background-dex2oat-threads=2

# Keep a few app processes ready, so that opening an app does not wait for a fork.
PRODUCT_SYSTEM_PROPERTIES += \
    dalvik.vm.usap_pool_enabled=true

# Let apps read and write shared storage without a detour through MediaProvider
PRODUCT_PRODUCT_PROPERTIES += persist.sys.fuse.passthrough.enable=true

# Load the gralloc mapper once in zygote instead of in every app. The name is
# the suffix of the mapper library, see Gralloc5Mapper::preload().
PRODUCT_SYSTEM_PROPERTIES += ro.ui.gralloc5_mapper_suffix=minigbm_upstream

# The display controller cannot scale. Without this, one scaled layer fails the
# whole test commit and every layer falls back to the GPU.
PRODUCT_VENDOR_PROPERTIES += vendor.hwc.drm.scale_with_gpu=1

# Time for apps and for SurfaceFlinger to finish a frame, in ns. The default is
# 16.7 ms and 15.7 ms. Usually SurfaceFlinger needs less, so apps get 20.5 ms; it
# keeps more while windows open ("early") or the GPU composes ("earlyGl"). Late
# frames of the app drawer fall from 6.6 % to 2.9 %. Keep each sum below two
# refreshes (33.3 ms), more can add a frame of delay.
PRODUCT_VENDOR_PROPERTIES += \
    debug.sf.use_phase_offsets_as_durations=1 \
    debug.sf.late.sf.duration=10500000 \
    debug.sf.late.app.duration=20500000 \
    debug.sf.early.sf.duration=16000000 \
    debug.sf.early.app.duration=16500000 \
    debug.sf.earlyGl.sf.duration=13500000 \
    debug.sf.earlyGl.app.duration=19000000

# Boot animation
TARGET_SCREEN_HEIGHT := 1920
TARGET_SCREEN_WIDTH := 1080

# ConsumerIR
TARGET_HAS_IR := true

# Dalvik heap
$(call inherit-product, frameworks/native/build/phone-xhdpi-4096-dalvik-heap.mk)

# Firmware
PRODUCT_COPY_FILES += \
    vendor/xiaomi/msm8953-common/proprietary/vendor/firmware/a506_zap.b00:$(TARGET_COPY_OUT_ODM)/firmware/qcom/msm8953/xiaomi/tissot/a506_zap.b00 \
    vendor/xiaomi/msm8953-common/proprietary/vendor/firmware/a506_zap.b01:$(TARGET_COPY_OUT_ODM)/firmware/qcom/msm8953/xiaomi/tissot/a506_zap.b01 \
    vendor/xiaomi/msm8953-common/proprietary/vendor/firmware/a506_zap.b02:$(TARGET_COPY_OUT_ODM)/firmware/qcom/msm8953/xiaomi/tissot/a506_zap.b02 \
    vendor/xiaomi/msm8953-common/proprietary/vendor/firmware/a506_zap.mdt:$(TARGET_COPY_OUT_ODM)/firmware/qcom/msm8953/xiaomi/tissot/a506_zap.mdt

PRODUCT_PACKAGES += \
    all_symlink_firmware_tissot

# GNSS, by the modem
PRODUCT_PACKAGES += \
    android.hardware.gnss-service.qmi-loc \
    android.hardware.location.gps.prebuilt.xml

# Init
PRODUCT_PACKAGES += \
    fstab.tissot \
    fstab.tissot.ramdisk \
    init.tissot.rc \
    init.mi8953_a.rc \
    ueventd.tissot.rc \
    ueventd.mi8953_a.rc

PRODUCT_PACKAGES += \
    use_memfd.rc

$(call soong_config_set,mainline_common_libinit,set_properties_from,devicetree)

# Input
PRODUCT_PACKAGES += \
    ts_vkeys.kl

TARGET_TOUCHSCREEN_HAS_VIRTUAL_KEYS := true

# Kernel
PRODUCT_PACKAGES += \
    modules.load.normal

# Overlay
DEVICE_PACKAGE_OVERLAYS += \
    $(TARGET_DEVICE_PATH)/../mi8953_a/overlays/overlay

# Radio
TARGET_RADIO_HAL := mm-radio

# SoC
TARGET_QCOM_SOC := msm8953

# Soong namespaces
PRODUCT_SOONG_NAMESPACES += \
    $(TARGET_DEVICE_PATH) \
    device/xiaomi/mi89xx-mainline/mi8953_a \
    kernel/mainline/configs
