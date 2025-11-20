import AppKit

class DoNotDisturbSwitch {
    @MainActor
    func currentStatus() async -> Bool {
        do {
            let result = try await DoNotDisturbShell.status.runAppleScript()
            return result == "true"
        } catch {
            return false
        }
    }

    @MainActor
    func toggle() async -> Bool {
        do {
            let isEnabled = await currentStatus()
            if isEnabled {
                // If enabled, we want to disable it.
                // The 'off' script tries to click the FocusModes icon to turn it off.
                _ = try await DoNotDisturbShell.off.runAppleScript()
                return false
            } else {
                // If disabled, we want to enable it.
                _ = try await DoNotDisturbShell.on.runAppleScript()
                return true
            }
        } catch {
            return await currentStatus()
        }
    }
}
