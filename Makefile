export ARCHS = arm64 arm64e
export TARGET = iphone:clang:26.5:15.0

ROOTLESS ?= 0
INSTALL_TARGET_PROCESSES = SpringBoard ScreenshotServicesService
export PACKAGE_VERSION = 4.1.1

ifeq ($(ROOTLESS),1)
	export THEOS_PACKAGE_SCHEME = rootless
endif

include $(THEOS)/makefiles/common.mk

SUBPROJECTS += AndroBar
SUBPROJECTS += AndroBarPrefs
SUBPROJECTS += AndroBarScreenshots
SUBPROJECTS += AndroBarApps
SUBPROJECTS += AndroBarCC
include $(THEOS_MAKE_PATH)/aggregate.mk
