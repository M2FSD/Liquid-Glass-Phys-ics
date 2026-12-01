```makefile
THEOS_PACKAGE_SCHEME = rootless
ARCHS = arm64
TARGET := iphone:clang:latest:15.0

include $(THEOS)/makefiles/common.mk

BUNDLE_NAME = LiquidGlassPhysicsPrefs

LiquidGlassPhysicsPrefs_FILES = LGPRootListController.m
LiquidGlassPhysicsPrefs_FRAMEWORKS = UIKit
LiquidGlassPhysicsPrefs_PRIVATE_FRAMEWORKS = Preferences
LiquidGlassPhysicsPrefs_INSTALL_PATH = /Library/PreferenceBundles
LiquidGlassPhysicsPrefs_CFLAGS = -fobjc-arc

include $(THEOS_MAKE_PATH)/bundle.mk
