# NotificationAutoAllow

rootless Theos tweak：拦截 App 首次弹出的通知权限请求，直接返回「允许」，弹窗不再出现。

## 目录结构

```
NotificationAutoAllow/
├── Tweak.xm                      # 核心 hook 代码
├── Makefile                      # rootless 构建配置
├── control                       # 包元信息
├── NotificationAutoAllow.plist   # 注入过滤器（所有 UIKit App）
└── README.md
```

## 原理

1. `%hook UNUserNotificationCenter`
   - `-requestAuthorizationWithOptions:completionHandler:` 直接回调 `YES`，跳过系统授权弹窗。
2. `%hook UNNotificationSettings`
   - `authorizationStatus` / `alertSetting` / `soundSetting` / `badgeSetting` 等全部返回「已开启」，
     防止 App 二次查询后仍认为未授权。

注入范围由 `NotificationAutoAllow.plist` 的 `Bundles = com.apple.UIKit` 决定，即所有 App 进程。

## 编译

在已配置 Theos 的 macOS 上：

```bash
cd NotificationAutoAllow
make clean
make package
```

产物：`packages/com.anonymous.notificationautoallow_1.0.0_iphoneos-arm64.deb`

> 若你的 Theos 较老不支持 `THEOS_PACKAGE_SCHEME = rootless`，请升级 Theos，
> 或手动把 Makefile 顶部的该行替换为你的 rootless 模板设置。

## 安装

用 Sileo / Zebra 安装 deb，或命令行：

```bash
sudo dpkg -i com.anonymous.notificationautoallow_1.0.0_iphoneos-arm64.deb
sudo killall -9 SpringBoard
```

安装后首次打开任意 App 请求通知权限时，不再弹窗，直接视为已允许。

## 依赖说明

- rootless（Dopamine / ElleKit）：`Depends: ellekit` 或 `mobilesubstrate`
- relaxin / libhooker 环境：`Depends: mobilesubstrate`（libhooker 兼容层）

## 重要限制（务必阅读）

本 tweak 是 **App 侧 hook**：

- ✅ 效果：App 认为通知已授权，**不会再弹授权窗口**，也不会因未授权禁用功能。
- ⚠️ 系统层面：`usernotificationsd` 里的真实授权状态可能仍是「未决定」，
  因此 **远程推送到达时，系统可能仍不显示横幅**。

如果你需要「真正在系统里授权、能收到推送横幅」，有两条路：

1. 手动去 `设置 → 通知 → 对应 App` 打开开关（一次即可）。
2. 需要更底层的 hook（拦截 `usernotificationsd` 的 XPC 授权请求并写库），
   复杂度与风险都高，本工程不包含。

如果只是想让 App 顺利跳过授权弹窗进入主界面，这个版本完全够用。

## 卸载

```bash
sudo dpkg -r com.anonymous.notificationautoallow
sudo killall -9 SpringBoard
```
