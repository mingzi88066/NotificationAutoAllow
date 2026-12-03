TARGET := iphone:clang:latest:15.0
ARCHS = arm64 arm64e

# rootless 打包（relaxin / Dopamine / roothide 等隐根环境）
THEOS_PACKAGE_SCHEME = rootless

INSTALL_TARGET_PROCESSES = SpringBoard

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = NotificationAutoAllow

NotificationAutoAllow_FILES = Tweak.xm
NotificationAutoAllow_CFLAGS = -fobjc-arc
NotificationAutoAllow_FRAMEWORKS = UIKit UserNotifications

include $(THEOS_MAKE_PATH)/tweak.mk
