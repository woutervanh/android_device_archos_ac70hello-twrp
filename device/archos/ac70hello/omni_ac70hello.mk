$(call inherit-product, vendor/omni/config/common.mk)

PRODUCT_DEVICE := ac70hello
PRODUCT_NAME := omni_ac70hello
PRODUCT_BRAND := Archos
PRODUCT_MODEL := Hello 7
PRODUCT_MANUFACTURER := Archos

PRODUCT_PACKAGES += \
    init \
    lshal
