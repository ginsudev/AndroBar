MODULES = shook

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = AndroBar

AndroBar_PRIVATE_FRAMEWORKS = SpringBoard SpringBoardHome SpringBoardFoundation MaterialKit CoverSheet FrontBoard AccessibilityPhysicalInteraction
AndroBar_FILES = $(shell find Sources/AndroBar -name '*.swift')
AndroBar_FILES += $(shell find Sources/AndroBarC -name '*.m' -o -name '*.c' -o -name '*.mm' -o -name '*.cpp')
AndroBar_FILES += $(shell find Sources/AndroBarLoader -name '*.m' -o -name '*.c' -o -name '*.mm' -o -name '*.cpp')
AndroBar_SWIFTFLAGS = -ISources/AndroBarC/include
AndroBar_CFLAGS = -fobjc-arc -ISources/AndroBarC/include -ISources/AndroBarLoader/include

include $(THEOS_MAKE_PATH)/tweak.mk
