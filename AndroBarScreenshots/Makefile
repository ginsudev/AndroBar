MODULES = shook

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = AndroBarScreenshots

AndroBarScreenshots_FILES = $(shell find Sources/AndroBarScreenshots -name '*.swift')
AndroBarScreenshots_FILES += $(shell find Sources/AndroBarScreenshotsLoader -name '*.m')
AndroBarScreenshots_CFLAGS = -fobjc-arc -ISources/AndroBarScreenshotsLoader/include

include $(THEOS_MAKE_PATH)/tweak.mk
