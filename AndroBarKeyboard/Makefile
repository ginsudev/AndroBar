MODULES = shook

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = AndroBarKeyboard

AndroBarKeyboard_FILES = $(shell find Sources/AndroBarKeyboard -name '*.swift')
AndroBarKeyboard_FILES += $(shell find Sources/AndroBarKeyboardLoader -name '*.m')
AndroBarKeyboard_CFLAGS = -fobjc-arc -ISources/AndroBarKeyboardLoader/include

include $(THEOS_MAKE_PATH)/tweak.mk
