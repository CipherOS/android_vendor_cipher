# Allow vendor/extra to override any property by setting it first
$(call inherit-product-if-exists, vendor/extra/product.mk)

PRODUCT_BRAND := CipherOS

# Bootanimation
include vendor/cipher/config/bootanimation.mk

PRODUCT_BUILD_PROP_OVERRIDES += BUILD_UTC_DATE=0

ifeq ($(PRODUCT_GMS_CLIENTID_BASE),)
PRODUCT_SYSTEM_DEFAULT_PROPERTIES += \
    ro.com.google.clientidbase=android-google
else
PRODUCT_SYSTEM_DEFAULT_PROPERTIES += \
    ro.com.google.clientidbase=$(PRODUCT_GMS_CLIENTID_BASE)
endif

ifeq ($(TARGET_BUILD_VARIANT),eng)
# Disable ADB authentication
PRODUCT_SYSTEM_DEFAULT_PROPERTIES += ro.adb.secure=0
else
# Enable ADB authentication
PRODUCT_SYSTEM_DEFAULT_PROPERTIES += ro.adb.secure=1

# Disable extra StrictMode features on all non-engineering builds
PRODUCT_SYSTEM_DEFAULT_PROPERTIES += persist.sys.strictmode.disable=true
endif

# Test Build Tag
ifeq ($(CIPHER_TEST),true)
    CIPHER_BUILD := DEVELOPER
    PRODUCT_SYSTEM_DEFAULT_PROPERTIES += ro.adb.secure=0
endif

# Backup Tool
PRODUCT_COPY_FILES += \
    vendor/cipher/prebuilt/common/bin/backuptool.sh:install/bin/backuptool.sh \
    vendor/cipher/prebuilt/common/bin/backuptool.functions:install/bin/backuptool.functions \
    vendor/cipher/prebuilt/common/bin/50-lineage.sh:$(TARGET_COPY_OUT_SYSTEM)/addon.d/50-lineage.sh

ifneq ($(strip $(AB_OTA_PARTITIONS) $(AB_OTA_POSTINSTALL_CONFIG)),)
PRODUCT_COPY_FILES += \
    vendor/cipher/prebuilt/common/bin/backuptool_ab.sh:$(TARGET_COPY_OUT_SYSTEM)/bin/backuptool_ab.sh \
    vendor/cipher/prebuilt/common/bin/backuptool_ab.functions:$(TARGET_COPY_OUT_SYSTEM)/bin/backuptool_ab.functions \
    vendor/cipher/prebuilt/common/bin/backuptool_postinstall.sh:$(TARGET_COPY_OUT_SYSTEM)/bin/backuptool_postinstall.sh
ifneq ($(TARGET_BUILD_VARIANT),user)
PRODUCT_SYSTEM_DEFAULT_PROPERTIES += \
    ro.ota.allow_downgrade=true
endif
endif

# Backup Services whitelist
PRODUCT_COPY_FILES += \
    vendor/cipher/config/permissions/backup.xml:$(TARGET_COPY_OUT_SYSTEM)/etc/sysconfig/backup.xml

# Cloned app exemption
PRODUCT_COPY_FILES += \
    vendor/cipher/prebuilt/common/etc/sysconfig/preinstalled-packages-platform-cipher-product.xml:$(TARGET_COPY_OUT_PRODUCT)/etc/sysconfig/preinstalled-packages-platform-cipher-product.xml

# permission Priv-App
PRODUCT_COPY_FILES += \
    vendor/cipher/config/permissions/privapp-permissions-omni.xml:system/etc/permissions/privapp-permissions-omni.xml

# Copy all Lineage-specific init rc files
$(foreach f,$(wildcard vendor/cipher/prebuilt/common/etc/init/*.rc),\
	$(eval PRODUCT_COPY_FILES += $(f):$(TARGET_COPY_OUT_SYSTEM)/etc/init/$(notdir $f)))

# Enable Android Beam on all targets
PRODUCT_COPY_FILES += \
    vendor/cipher/config/permissions/android.software.nfc.beam.xml:$(TARGET_COPY_OUT_SYSTEM)/etc/permissions/android.software.nfc.beam.xml

# Enable SIP+VoIP on all targets
PRODUCT_COPY_FILES += \
    frameworks/native/data/etc/android.software.sip.voip.xml:$(TARGET_COPY_OUT_SYSTEM)/etc/permissions/android.software.sip.voip.xml

# Enable wireless Xbox 360 controller support
PRODUCT_COPY_FILES += \
    frameworks/base/data/keyboards/Vendor_045e_Product_028e.kl:$(TARGET_COPY_OUT_SYSTEM)/usr/keylayout/Vendor_045e_Product_0719.kl

# CipherOS
PRODUCT_COPY_FILES += \
    vendor/cipher/config/permissions/com.cipheros.android.xml:$(TARGET_COPY_OUT_SYSTEM)/etc/permissions/com.cipheros.android.xml

# Disable remote keyguard animation
PRODUCT_SYSTEM_DEFAULT_PROPERTIES += \
    persist.wm.enable_remote_keyguard_animation=0

# Enforce privapp-permissions whitelist
PRODUCT_SYSTEM_DEFAULT_PROPERTIES += \
    ro.control_privapp_permissions=enforce

# Fonts
include vendor/cipher/config/fonts.mk

# Include AOSP audio files
include vendor/cipher/config/aosp_audio.mk

# Include Cipher audio files
include vendor/cipher/config/cipher_audio.mk

# Do not include art debug targets
PRODUCT_ART_TARGET_INCLUDE_DEBUG_BUILD := false
PRODUCT_DEX_PREOPT_DEFAULT_COMPILER_FILTER := everything
PRODUCT_MINIMIZE_JAVA_DEBUG_INFO := true
USE_DEX2OAT_DEBUG := false
PRODUCT_OTHER_JAVA_DEBUG_INFO := false

# Dex
PRODUCT_USE_PROFILE_FOR_BOOT_IMAGE := true
PRODUCT_DEX_PREOPT_BOOT_IMAGE_PROFILE_LOCATION := frameworks/base/boot/boot-image-profile.txt
PRODUCT_SYSTEM_SERVER_COMPILER_FILTER := speed-profile
PRODUCT_ALWAYS_PREOPT_EXTRACTED_APK := true
PRODUCT_SYSTEM_DEFAULT_PROPERTIES += \
    pm.dexopt.install=speed-profile \
    pm.dexopt.install-bulk=speed-profile \
    pm.dexopt.bg-dexopt=speed-profile \
    pm.dexopt.ab-ota=speed-profile \
    pm.dexopt.shared=quicken \
    pm.dexopt.first-boot=verify \
    pm.dexopt.boot-after-ota=verify \
    pm.dexopt.boot-after-mainline-update=verify \
    pm.dexopt.inactive=verify \
    dalvik.vm.usap_pool_enabled=true \
    dalvik.vm.madvise.artfile.size=104857600

# set threshold to filter unused apps
PRODUCT_SYSTEM_PROPERTIES += \
  pm.dexopt.downgrade_after_inactive_days=10

# Do not generate libartd.
PRODUCT_ART_TARGET_INCLUDE_DEBUG_BUILD := false

# Compress APEXes and use EROFS for APEX payloads (kernel 5.10+ only)
CIPHER_COMPRESSED_APEX ?= false
ifeq ($(CIPHER_COMPRESSED_APEX), true)
PRODUCT_DEFAULT_APEX_PAYLOAD_TYPE := erofs
PRODUCT_COMPRESSED_APEX := true
endif

# Strip the local variable table and the local variable type table to reduce
# the size of the system image. This has no bearing on stack traces, but will
# leave less information available via JDWP.
PRODUCT_MINIMIZE_JAVA_DEBUG_INFO := true

# Disable vendor restrictions
PRODUCT_RESTRICT_VENDOR_FILES := false

# Bootanimation
TARGET_SCREEN_WIDTH ?= 1080
TARGET_SCREEN_HEIGHT ?= 1920
PRODUCT_PACKAGES += \
    bootanimation.zip

# AOSP packages
PRODUCT_PACKAGES += \
    Terminal

# GameMode
PRODUCT_PACKAGES += \
    GameSpace
    
# Misc packages
PRODUCT_PACKAGES += \
    SetupWizard

# Themes
PRODUCT_PACKAGES += \
    AndroidBlackThemeOverlay \
    AndroidLightThemeOverlay \
    CipherThemesStub \
    ThemePicker

# Config
PRODUCT_PACKAGES += \
    SimpleDeviceConfig

# Disable default frame rate limit for games
PRODUCT_PRODUCT_PROPERTIES += \
    debug.graphics.game_default_frame_rate.disabled=true

# Extra tools in Lineage
PRODUCT_PACKAGES += \
    7z \
    awk \
    bash \
    bzip2 \
    curl \
    getcap \
    htop \
    lib7z \
    libsepol \
    nano \
    pigz \
    setcap \
    unrar \
    vim \
    zip

# Filesystems tools
PRODUCT_PACKAGES += \
    fsck.exfat \
    fsck.ntfs \
    mke2fs \
    mkfs.exfat \
    mkfs.ntfs \
    mount.ntfs

# Openssh
PRODUCT_PACKAGES += \
    scp \
    sftp \
    ssh \
    sshd \
    sshd_config \
    ssh-keygen \
    start-ssh

# rsync
PRODUCT_PACKAGES += \
    rsync

# OmniJaws
PRODUCT_PACKAGES += \
    OmniJaws

# Disable RescueParty due to high risk of data loss
PRODUCT_PRODUCT_PROPERTIES += \
    persist.sys.disable_rescue=true

# Cipher Audio
PRODUCT_COPY_FILES += \
    $(call find-copy-subdir-files,*,vendor/cipher/prebuilt/media,$(TARGET_COPY_OUT_PRODUCT)/media)

PRODUCT_PRODUCT_PROPERTIES += \
    ro.config.ringtone?=Itsrealme.ogg \
    ro.config.notification_sound?=realme_jingle.ogg \
    ro.config.alarm_alert?=rise.ogg

# Storage manager
PRODUCT_SYSTEM_DEFAULT_PROPERTIES += \
    ro.storage_manager.enabled=true

# These packages are excluded from user builds
PRODUCT_PACKAGES_DEBUG += \
    procmem

# Root
PRODUCT_PACKAGES += \
    adb_root
ifneq ($(TARGET_BUILD_VARIANT),user)
ifeq ($(WITH_SU),true)
PRODUCT_PACKAGES += \
    su
endif
endif

# Multiuser
PRODUCT_PACKAGES += \
    Multiuser

PRODUCT_COPY_FILES += \
    vendor/cipher/config/permissions/whitelist_com.android.multiuser.xml:$(TARGET_COPY_OUT_SYSTEM_EXT)/etc/permissions/whitelist_com.android.multiuser.xml

# SetupWizard
PRODUCT_PRODUCT_PROPERTIES += \
    setupwizard.theme=glif_v4 \
    setupwizard.feature.day_night_mode_enabled=true

# SystemUI
PRODUCT_DEXPREOPT_SPEED_APPS += \
    GameSpace \
    Settings \
    SystemUI

PRODUCT_SYSTEM_DEFAULT_PROPERTIES += \
    dalvik.vm.systemuicompilerfilter=speed

PRODUCT_ENFORCE_RRO_EXCLUDED_OVERLAYS += vendor/cipher/overlay
DEVICE_PACKAGE_OVERLAYS += \
    vendor/cipher/overlay/common \
    vendor/cipher/overlay/no-rro

PRODUCT_PACKAGES += \
    CipherFrameworksOverlay \
    CipherNfcOverlay \
    DocumentsUIOverlay \
    NetworkStackOverlay \
    PermissionControllerOverlay


### Cipher Versioning Stuff Starts here 
PRODUCT_VERSION_MAJOR = 8.0
PRODUCT_VERSION_MINOR = ALNITAK
CIPHER_BUILD := UNOFFICIAL
CIPHER_BUILD_ZIP_TYPE := VANILLA

# Cipher Props
PRODUCT_SYSTEM_DEFAULT_PROPERTIES += \
  ro.cipher.version=$(PRODUCT_VERSION_MAJOR).$(PRODUCT_VERSION_MINOR) \
  ro.cipher.version.major=$(PRODUCT_VERSION_MAJOR) \
  ro.cipher.version.minor=$(PRODUCT_VERSION_MINOR) \
  ro.cipher.maintainer=$(CIPHER_MAINTAINER) \
  ro.cipher.battery.capacity=$(CIPHER_BATTERY) \
  ro.cipher.screen.size=$(CIPHER_SCREEN)

## Cipher Build ID 
# Cipher Build ID Config:
#  - C36  => Cipher Release 3.6 , Cipher <Release Version Major> <Release Version Minor
#  - SB  => SB - Stable, BT - Beta, AL - Alpha, IT - Internal
#  - S   => Android Version
#  - 32   => Android API Level (32 = Sv2)
#  - RL04 => RL - Release, DP - Development

PLATFORM_CIPHER_BUILD_ID := C80.SB.X1.37.RL01

PRODUCT_SYSTEM_DEFAULT_PROPERTIES += \
  ro.cipher.build.id=$(PLATFORM_CIPHER_BUILD_ID)

## Cipher Build ID Config End

# Define Official & Unofficial Builds
ifeq ($(CIPHER_OFFICIAL), true)
   # $(call inherit-product, vendor/apps/apps.mk)
    CIPHER_BUILD := OFFICIAL
    PRODUCT_PACKAGES += \
    Updater \
    CipherShades \
    CipherWidget
endif

PRODUCT_SYSTEM_DEFAULT_PROPERTIES += \
  ro.cipher.status=$(CIPHER_BUILD)

# Gapps
CIPHER_GAPPS ?= false
ifeq ($(CIPHER_GAPPS), true)
    ifeq ($(CIPHER_GO), true)
        $(call inherit-product, vendor/partner_gms/products/gms_go_2gb.mk)
    else
        $(call inherit-product, vendor/partner_gms/products/gms.mk)
    endif
    CIPHER_BUILD_ZIP_TYPE := GAPPS
endif

PRODUCT_SYSTEM_DEFAULT_PROPERTIES += \
  ro.cipher.ziptype=$(CIPHER_BUILD_ZIP_TYPE)

# CipherOS Go Edition
ifeq ($(CIPHER_GO), true)
    $(call inherit-product, build/make/target/product/go_defaults.mk)
    $(warning CIPHER_GO is defined, building CipherOS Go Edition)
    CIPHER_BUILD_ZIP_TYPE := GO

endif

# ExactCalculator
ifeq ($(CIPHER_GAPPS), false)
PRODUCT_PACKAGES += \
    ExactCalculator
endif
## Cipher Versioning Vars End


# Add Face Unlock for Cipher
TARGET_FACE_UNLOCK_SUPPORTED ?= true
ifeq ($(TARGET_FACE_UNLOCK_SUPPORTED),true)
# Face Unlock
PRODUCT_PACKAGES += \
    ParanoidSense
PRODUCT_SYSTEM_EXT_PROPERTIES += \
    ro.face.sense_service=true
PRODUCT_COPY_FILES += \
    frameworks/native/data/etc/android.hardware.biometrics.face.xml:$(TARGET_COPY_OUT_SYSTEM)/etc/permissions/android.hardware.biometrics.face.xml
endif

# Add CipherOS Stuff 
CIPHER_VERSION := CipherOS-$(PRODUCT_VERSION_MAJOR)-$(PRODUCT_VERSION_MINOR)-$(TARGET_PRODUCT)-$(shell date +%Y%m%d-%H%M)-$(CIPHER_BUILD)-$(CIPHER_BUILD_ZIP_TYPE)
CIPHER_DISPLAY_VERSION := CipherOS-$(PRODUCT_VERSION_MAJOR)-$(PRODUCT_VERSION_MINOR)-$(TARGET_PRODUCT)-$(CIPHER_BUILD)-$(CIPHER_BUILD_ZIP_TYPE)
LINEAGE_VERSION := $(CIPHER_VERSION)

PRODUCT_SYSTEM_DEFAULT_PROPERTIES += \
  ro.cipher.build.date=$(shell LC_ALL=en_US.utf8 date "+%d_%B_%Y") \

# Blur
CIPHER_BLUR ?= true
ifeq ($(CIPHER_BLUR), true)
PRODUCT_PRODUCT_PROPERTIES += \
    ro.sf.blurs_are_expensive=1 \
    ro.surface_flinger.supports_background_blur=1

DEVICE_PACKAGE_OVERLAYS += vendor/cipher/overlay/blur
endif

# SurfaceFlinger boost
ifeq ($(SURFACE_FLINGER_BOOST),true)
PRODUCT_PRODUCT_PROPERTIES += \
    ro.surface_flinger.uclamp.min=135
endif

# One Handed Mode
PRODUCT_PROPERTY_OVERRIDES += \
    ro.support_one_handed_mode=true

# Enable SystemUIDialog volume panel
PRODUCT_SYSTEM_DEFAULT_PROPERTIES += \
    sys.fflag.override.settings_volume_panel_in_systemui=true

-include $(WORKSPACE)/build_env/image-auto-bits.mk
-include vendor/cipher/config/partner_gms.mk


# SystemUIClocks
PRODUCT_USES_SYSTEMUICLOCKS ?= false
ifeq ($(PRODUCT_USES_SYSTEMUICLOCKS), true)
    $(call inherit-product, vendor/SystemUIClocks/product.mk)
endif

# Enable Material Design 3 Expressive
CIPHER_EXPRESSIVE ?= true
ifeq ($(CIPHER_EXPRESSIVE), true)
PRODUCT_PRODUCT_PROPERTIES += \
    is_expressive_design_enabled=true
endif

# Enable background blur for widget picker
PRODUCT_SYSTEM_EXT_PROPERTIES += \
    ro.launcher.depth.widget=true

# Inherit vendor/cipher-apps if exists
$(call inherit-product-if-exists, vendor/cipher-apps/cipher-apps.mk)
