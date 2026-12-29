MODULES = shook

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = AndroBarApps

AndroBarApps_FILES = $(shell find Sources/AndroBarApps -name '*.swift')
AndroBarApps_FILES += $(shell find Sources/AndroBarAppsLoader -name '*.m')
AndroBarApps_CFLAGS = -fobjc-arc -ISources/AndroBarAppsLoader/include

include $(THEOS_MAKE_PATH)/tweak.mk
