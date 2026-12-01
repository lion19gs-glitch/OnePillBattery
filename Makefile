TARGET := iphone:clang:latest:12.0
ARCHS = arm64 arm64e
INSTALL_TARGET_PROCESSES = SpringBoard

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = OnePillBattery

OnePillBattery_FILES = Tweak.xm
OnePillBattery_CFLAGS = -fobjc-arc -Wno-deprecated-declarations
OnePillBattery_FRAMEWORKS = UIKit QuartzCore

include $(THEOS_MAKE_PATH)/tweak.mk
