# ART
ART_BUILD_TARGET_NDEBUG := true
ART_BUILD_TARGET_DEBUG := false
ART_BUILD_HOST_NDEBUG := true
ART_BUILD_HOST_DEBUG := false
WITH_DEXPREOPT_DEBUG_INFO := false

# GSI products inherit AOSP's Soong-defined system image (android_gsi), which
# doesn't know about our packages. Build the system image from PRODUCT_PACKAGES
# instead. This is set here because board config runs after product config.
ifneq ($(PRODUCT_SOONG_DEFINED_SYSTEM_IMAGE),)
USE_SOONG_DEFINED_SYSTEM_IMAGE := false
endif

ifeq ($(BOARD_USES_QCOM_HARDWARE),true)
include vendor/cipher/config/BoardConfigQcom.mk
endif

-include vendor/cipher/config/BoardConfigSoong.mk
