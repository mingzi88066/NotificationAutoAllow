#import <UIKit/UIKit.h>
#import <UserNotifications/UserNotifications.h>

// ============================================================
//  NotificationAutoAllow
//  自动允许 App 首次弹出的通知权限请求（rootless）
//
//  原理：
//   拦截 UNUserNotificationCenter 的
//   -requestAuthorizationWithOptions:completionHandler:
//   直接把 granted 置为 YES 回调，系统弹窗不再出现。
//
//   同时 hook UNNotificationSettings 的各个 getter，
//   让 App 读到的授权状态一致为"已允许"，
//   避免个别 App 二次检测后仍禁用功能。
// ============================================================

%hook UNUserNotificationCenter

- (void)requestAuthorizationWithOptions:(UNAuthorizationOptions)options
                      completionHandler:(void (^)(BOOL granted, NSError *error))completionHandler {
    if (completionHandler) {
        // 主线程回调，和系统行为保持一致
        dispatch_async(dispatch_get_main_queue(), ^{
            completionHandler(YES, nil);
        });
    }
}

%end


%hook UNNotificationSettings

- (UNAuthorizationStatus)authorizationStatus {
    return UNAuthorizationStatusAuthorized;
}

- (UNNotificationSetting)alertSetting {
    return UNNotificationSettingEnabled;
}

- (UNNotificationSetting)soundSetting {
    return UNNotificationSettingEnabled;
}

- (UNNotificationSetting)badgeSetting {
    return UNNotificationSettingEnabled;
}

- (UNNotificationSetting)notificationCenterSetting {
    return UNNotificationSettingEnabled;
}

- (UNNotificationSetting)lockScreenSetting {
    return UNNotificationSettingEnabled;
}

%end
