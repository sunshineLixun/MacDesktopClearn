# ScreenClear

一个简洁的 macOS 菜单栏应用，帮助你一键隐藏桌面图标，保持桌面整洁。

## 功能特性

- 🖥️ **一键隐藏桌面文件** - 快速清空桌面，保持整洁
- 📍 **菜单栏常驻** - 轻量级，不占用 Dock 空间
- ⌨️ **快捷键支持** - 使用 ⌘D 快速切换
- 💾 **状态持久化** - 自动保存隐藏状态，重启后保持

## 快速开始

### 构建应用

```bash
cd ScreenClear
xcodebuild -project ScreenClear.xcodeproj -scheme ScreenClear -configuration Release build
```

### 运行应用

```bash
open "/Users/mac/Library/Developer/Xcode/DerivedData/ScreenClear-*/Build/Products/Debug/ScreenClear.app"
```

或使用提供的启动脚本：

```bash
./run.sh
```

## 使用说明

1. 启动应用后，菜单栏会出现一个眼睛图标 👁️
2. 点击图标，选择「隐藏桌面文件」或使用快捷键 ⌘D
3. 桌面上的所有文件和文件夹将立即隐藏
4. 再次点击或使用快捷键可切换回显示状态
5. 菜单中的状态栏会实时显示当前桌面状态

## 系统要求

- macOS 12.0 (Monterey) 或更高版本
- Xcode 14.0 或更高版本（仅开发需要）

## 权限说明

应用需要以下权限才能正常工作：

- **自动化权限** - 用于控制 Finder 隐藏/显示桌面图标

首次使用时，系统会提示授予自动化权限。如果没有授权，可以前往：

**系统设置 > 隐私与安全性 > 自动化**

允许 ScreenClear 控制 Finder。

## 项目结构

```
ScreenClear/
├── ScreenClear/
│   ├── ScreenClearApp.swift       # 主应用和菜单栏逻辑
│   ├── DesktopManager.swift       # 桌面文件管理
│   ├── NotificationManager.swift  # 通知管理器
│   ├── Defines/
│   │   ├── HiddenDesktopSwitch.swift  # 桌面隐藏开关
│   │   └── SwitchError.swift          # 错误定义
│   ├── Info.plist                 # 应用配置
│   └── ScreenClear.entitlements   # 应用权限配置
└── run.sh                         # 快速启动脚本
```

## 技术实现

### 桌面隐藏机制

通过 `HiddenDesktopSwitch` 类实现桌面图标的隐藏和显示：

1. **修改 Finder 偏好设置**: 使用 `defaults write com.apple.finder CreateDesktop` 命令
2. **重启 Finder**: 通过 AppleScript 安全地退出并重启 Finder
3. **状态持久化**: 使用 UserDefaults 保存隐藏状态
4. **响应式更新**: 使用 Combine 框架实现状态变化的实时响应

### 菜单栏集成

- 使用 `NSStatusBar` API 创建菜单栏图标
- 根据桌面状态动态切换图标（eye.slash / eye.slash.fill）
- 实时更新菜单项标题和状态显示

## 常见问题

**Q: 隐藏桌面后，文件去哪了？**  
A: 文件仍然在桌面文件夹中，只是 Finder 不再显示它们。可以通过访达的「前往 > 个人 > 桌面」文件夹访问。

**Q: 如何设置开机自启动？**  
A: 在 系统设置 > 通用 > 登录项 中添加 ScreenClear 应用。

**Q: 为什么需要自动化权限？**  
A: 隐藏桌面图标需要修改 Finder 的设置并重启 Finder，这需要系统的自动化权限才能执行。

## 开发计划

- [ ] 支持自定义快捷键
- [ ] 添加偏好设置界面
- [ ] 支持更多桌面清理选项（如自动整理）
- [ ] 添加自动更新功能
- [ ] 支持导出/导入配置

## License

MIT License

## 作者

Created by mac on 2025/11/20
