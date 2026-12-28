include $(THEOS)/makefiles/common.mk

BUNDLE_NAME = AndroBarPrefs

# Inherited from the root Makefile via `export PACKAGE_VERSION`.
PACKAGE_VERSION ?= 0.0.0

AndroBarPrefs_FRAMEWORKS = SwiftUI
AndroBarPrefs_FILES = $(shell find Sources/AndroBarPrefs -name '*.swift') $(shell find Sources/AndroBarPrefsC -name '*.m' -o -name '*.c' -o -name '*.mm' -o -name '*.cpp')
AndroBarPrefs_SWIFTFLAGS = -ISources/AndroBarPrefsC/include
AndroBarPrefs_INSTALL_PATH = /Library/PreferenceBundles
AndroBarPrefs_CFLAGS = -fobjc-arc -ISources/AndroBarPrefsC/include

include $(THEOS_MAKE_PATH)/bundle.mk

# Inject the package version into the staged bundle's Info.plist.
after-AndroBarPrefs-stage::
	@plutil -replace CFBundleShortVersionString -string "$(PACKAGE_VERSION)" \
		"$(THEOS_STAGING_DIR)/Library/PreferenceBundles/AndroBarPrefs.bundle/Info.plist"
	@plutil -replace CFBundleVersion -string "$(PACKAGE_VERSION)" \
		"$(THEOS_STAGING_DIR)/Library/PreferenceBundles/AndroBarPrefs.bundle/Info.plist"
