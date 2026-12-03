TARGET := iphone:clang:latest:15.0
ARCHS = arm64

# rootless 打包（relaxin / Dopamine / roothide 等隐根环境）
THEOS_PACKAGE_SCHEME = rootless

INSTALL_TARGET_PROCESSES = SpringBoard

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = NotificationAutoAllow

NotificationAutoAllow_FILES = Tweak.xm
NotificationAutoAllow_CFLAGS = -fobjc-arc -fno-modules
NotificationAutoAllow_USE_MODULES = 0
NotificationAutoAllow_LDFLAGS = --ld-path=/opt/theos/toolchain/linux/iphone/bin/ld64.lld
ADDITIONAL_CFLAGS = -fno-modules -Wno-everything
NotificationAutoAllow_FRAMEWORKS = UIKit UserNotifications

include $(THEOS_MAKE_PATH)/tweak.mk
