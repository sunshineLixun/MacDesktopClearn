//
//  DesktopManager.swift
//  ScreenClear
//
//  Created by mac on 2025/11/20.
//

import Cocoa
import Combine
import Foundation

class DesktopManager {
    static let shared = DesktopManager()

    @Published var isDesktopHidden: Bool = false

    private let hiddenSwitch = HiddenDesktopSwitch()

    private init() {
        // Sync state on launch
        Task { @MainActor in
            self.isDesktopHidden = await hiddenSwitch.currentStatus()
        }
    }

    /// Hide all desktop files
    func hideDesktop() {
        print("🟢 hideDesktop() called")
        Task { @MainActor in
            let isHidden = await hiddenSwitch.currentStatus()
            if !isHidden {
                self.isDesktopHidden = await hiddenSwitch.toggle()
            } else {
                self.isDesktopHidden = true
            }
        }
    }

    /// Show all desktop files
    func showDesktop() {
        print("🟢 showDesktop() called")
        Task { @MainActor in
            let isHidden = await hiddenSwitch.currentStatus()
            if isHidden {
                self.isDesktopHidden = await hiddenSwitch.toggle()
            } else {
                self.isDesktopHidden = false
            }
        }
    }

    /// Toggle desktop visibility
    func toggleDesktop() {
        print("🟢 toggleDesktop() called")
        Task { @MainActor in
            self.isDesktopHidden = await hiddenSwitch.toggle()
        }
    }
}
