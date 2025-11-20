//
//  ScreenClearApp.swift
//  ScreenClear
//
//  Created by mac on 2025/11/20.
//

import Cocoa
import Combine
import SwiftUI

@main
struct ScreenClearApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate

    var body: some Scene {
        Settings {
            EmptyView()
        }
    }
}

class AppDelegate: NSObject, NSApplicationDelegate {
    var statusItem: NSStatusItem?
    var menu: NSMenu?

    let desktopManager = DesktopManager.shared
    let notificationManager = NotificationManager.shared

    var cancellables = Set<AnyCancellable>()

    func applicationDidFinishLaunching(_ notification: Notification) {
        // Create status bar item
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)

        if let button = statusItem?.button {
            // Use SF Symbol for menu bar icon
            button.image = NSImage(
                systemSymbolName: "eye.slash", accessibilityDescription: "ScreenClear")
            button.image?.isTemplate = true
        }

        // Create menu
        setupMenu()

        // Observe desktop manager state changes
        // This ensures we reflect the state from HiddenDesktopSwitch correctly
        desktopManager.$isDesktopHidden
            .receive(on: RunLoop.main)
            .sink { [weak self] _ in
                self?.updateMenu()
            }
            .store(in: &cancellables)

        // Observe notification manager state changes
        notificationManager.$isDoNotDisturbEnabled
            .receive(on: RunLoop.main)
            .sink { [weak self] _ in
                self?.updateMenu()
            }
            .store(in: &cancellables)

        // Don't show main window
        NSApplication.shared.setActivationPolicy(.accessory)

        // Request automation permissions on first launch
        requestAutomationPermissions()
    }

    /// Request automation permissions by executing a harmless AppleScript
    func requestAutomationPermissions() {
        // This will trigger the permission dialog if not already granted
        let script = """
            tell application "Finder"
                get name
            end tell
            """

        DispatchQueue.global(qos: .utility).async {
            var error: NSDictionary?
            if let appleScript = NSAppleScript(source: script) {
                appleScript.executeAndReturnError(&error)

                if let error = error {
                    print("Permission request error: \(error)")
                    // Show alert to guide user to grant permissions manually
                    DispatchQueue.main.async { [weak self] in
                        self?.showPermissionAlert()
                    }
                } else {
                    print("Automation permission granted or already exists")
                }
            }
        }
    }

    /// Show alert to guide user to grant permissions
    func showPermissionAlert() {
        let alert = NSAlert()
        alert.messageText = "需要自动化权限"
        alert.informativeText =
            "ScreenClear 需要控制 Finder 的权限来隐藏/显示桌面文件。\n\n请在弹出的对话框中点击「好」，或前往：\n系统设置 > 隐私与安全性 > 自动化\n允许 ScreenClear 控制 Finder。"
        alert.alertStyle = .informational
        alert.addButton(withTitle: "打开系统设置")
        alert.addButton(withTitle: "稍后")

        let response = alert.runModal()
        if response == .alertFirstButtonReturn {
            // Open System Settings to Privacy & Security > Automation
            if let url = URL(
                string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Automation"
            ) {
                NSWorkspace.shared.open(url)
            }
        }
    }

    func setupMenu() {
        menu = NSMenu()

        // Desktop toggle menu item
        let desktopItem = NSMenuItem(
            title: desktopManager.isDesktopHidden ? "显示桌面文件" : "隐藏桌面文件",
            action: #selector(toggleDesktop),
            keyEquivalent: "d"
        )
        desktopItem.target = self
        menu?.addItem(desktopItem)

        // Do Not Disturb toggle menu item
        // let dndItem = NSMenuItem(
        //     title: notificationManager.isDoNotDisturbEnabled ? "关闭勿扰模式" : "开启勿扰模式",
        //     action: #selector(toggleDoNotDisturb),
        //     keyEquivalent: "n"
        // )
        // dndItem.target = self
        // menu?.addItem(dndItem)

        menu?.addItem(NSMenuItem.separator())

        // Status item
        let statusMenuItem = NSMenuItem(title: "状态", action: nil, keyEquivalent: "")
        statusMenuItem.isEnabled = false
        menu?.addItem(statusMenuItem)

        let desktopStatus = NSMenuItem(
            title: "  桌面: \(desktopManager.isDesktopHidden ? "已隐藏" : "显示中")",
            action: nil,
            keyEquivalent: ""
        )
        desktopStatus.isEnabled = false
        menu?.addItem(desktopStatus)

        // let dndStatus = NSMenuItem(
        //     title: "  勿扰: \(notificationManager.isDoNotDisturbEnabled ? "已开启" : "已关闭")",
        //     action: nil,
        //     keyEquivalent: ""
        // )
        // dndStatus.isEnabled = false
        // menu?.addItem(dndStatus)

        menu?.addItem(NSMenuItem.separator())

        // Quit menu item
        let quitItem = NSMenuItem(
            title: "退出 ScreenClear",
            action: #selector(quitApp),
            keyEquivalent: "q"
        )
        quitItem.target = self
        menu?.addItem(quitItem)

        statusItem?.menu = menu
    }

    @objc func toggleDesktop() {
        print("⭐ toggleDesktop() action triggered from menu")
        desktopManager.toggleDesktop()
        // updateMenu() is now handled by the subscription to $isDesktopHidden
    }

    @objc func toggleDoNotDisturb() {
        notificationManager.toggleDoNotDisturb()
        // updateMenu() is now handled by the subscription to $isDoNotDisturbEnabled
    }

    @objc func quitApp() {
        NSApplication.shared.terminate(nil)
    }

    func updateMenu() {
        // Refresh menu to show updated status
        setupMenu()

        // Update menu bar icon based on state
        if let button = statusItem?.button {
            if desktopManager.isDesktopHidden || notificationManager.isDoNotDisturbEnabled {
                button.image = NSImage(
                    systemSymbolName: "eye.slash.fill",
                    accessibilityDescription: "ScreenClear Active")
            } else {
                button.image = NSImage(
                    systemSymbolName: "eye.slash", accessibilityDescription: "ScreenClear")
            }
            button.image?.isTemplate = true
        }
    }
}
