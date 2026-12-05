LOCAL_PATH := $(call my-dir)
ifeq ($(TARGET_DEVICE),ac70hello)
include $(call all-makefiles-under,$(LOCAL_PATH))
endif
