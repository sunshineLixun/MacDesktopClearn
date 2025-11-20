import AppKit

class HiddenDesktopSwitch {
    @MainActor
    func currentStatus() async -> Bool {
        do {
            let result = try await HideDesktopShell.status.runAppleScript(isShellCMD: true)

            if result == "0" {
                return true
            } else {
                return false
            }
        } catch {
            return false
        }
    }

    @MainActor
    func toggle() async -> Bool {
        do {
            let isHidden = await currentStatus()
            if isHidden {
                _ = try await HideDesktopShell.off.runAppleScript(isShellCMD: true)
                return false
            } else {
                _ = try await HideDesktopShell.on.runAppleScript(isShellCMD: true)
                return true
            }
        } catch {
            return await currentStatus()
        }
    }
}
