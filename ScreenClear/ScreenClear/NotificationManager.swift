import Cocoa
import Combine
import Foundation

class NotificationManager {
    static let shared = NotificationManager()

    @Published var isDoNotDisturbEnabled: Bool = false

    private let dndSwitch = DoNotDisturbSwitch()

    private init() {
        // Sync state on launch
        Task { @MainActor in
            self.isDoNotDisturbEnabled = await dndSwitch.currentStatus()
        }
    }

    /// Enable Do Not Disturb mode
    func enableDoNotDisturb() {
        Task { @MainActor in
            let isEnabled = await dndSwitch.currentStatus()
            if !isEnabled {
                self.isDoNotDisturbEnabled = await dndSwitch.toggle()
            } else {
                self.isDoNotDisturbEnabled = true
            }
        }
    }

    /// Disable Do Not Disturb mode
    func disableDoNotDisturb() {
        Task { @MainActor in
            let isEnabled = await dndSwitch.currentStatus()
            if isEnabled {
                self.isDoNotDisturbEnabled = await dndSwitch.toggle()
            } else {
                self.isDoNotDisturbEnabled = false
            }
        }
    }

    /// Toggle Do Not Disturb mode
    func toggleDoNotDisturb() {
        Task { @MainActor in
            self.isDoNotDisturbEnabled = await dndSwitch.toggle()
        }
    }
}
