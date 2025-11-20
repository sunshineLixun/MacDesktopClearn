public protocol SwitchShell {
    static var status: String { get }
    static var on: String { get }
    static var off: String { get }
}

public struct HideDesktopShell: SwitchShell {
    public static var status: String = "defaults read com.apple.finder CreateDesktop"
    public static var on: String = "defaults write com.apple.finder CreateDesktop 0; killall Finder"
    public static var off: String =
        "defaults write com.apple.finder CreateDesktop 1; killall Finder"
}

public struct DoNotDisturbShell: SwitchShell {
    // Check if "FocusModes" menu item exists in the menu bar (indicates DND/Focus is active)
    public static var status: String = """
        tell application "System Events"
            tell process "ControlCenter"
                return exists menu bar item "FocusModes" of menu bar 1
            end tell
        end tell
        """

    // Script to turn ON Do Not Disturb
    // Since we rely on UI scripting which toggles, we use the same script but the Swift logic determines when to call it.
    // However, to be safe, we can try to be more specific if possible, but the Control Center UI is just a checkbox.
    // So we will use the toggle script.
    public static var on: String = """
        tell application "System Events"
            tell process "ControlCenter"
                click menu bar item "Control Center" of menu bar 1
                delay 0.5
                if exists checkbox "Do Not Disturb" of group 1 of window "Control Center" then
                    click checkbox "Do Not Disturb" of group 1 of window "Control Center"
                end if
                key code 53 -- Escape
            end tell
        end tell
        """

    // Script to turn OFF Do Not Disturb
    // Similarly, we use the toggle mechanism.
    public static var off: String = """
        tell application "System Events"
            tell process "ControlCenter"
                click menu bar item "Control Center" of menu bar 1
                delay 0.5
                if exists checkbox "Do Not Disturb" of group 1 of window "Control Center" then
                    click checkbox "Do Not Disturb" of group 1 of window "Control Center"
                end if
                key code 53 -- Escape
            end tell
        end tell
        """
}
