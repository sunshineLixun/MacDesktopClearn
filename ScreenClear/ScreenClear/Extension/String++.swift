import Foundation
import OSAKit
import ScriptingBridge

extension String {
    @MainActor
    public func runAppleScript(isShellCMD: Bool = false, with administratorPrivilege: Bool = false)
        async throws -> String
    {
        var finalCommand = self
        if isShellCMD {
            finalCommand = "do shell script \"\(self)\""
        }
        if administratorPrivilege {
            finalCommand += " with prompt \"OnlySwitch\" with administrator privileges"
        }
        print("command:\(finalCommand)")
        return try await withCheckedThrowingContinuation { continuation in
            DispatchQueue.global(qos: .utility).async {
                var error: NSDictionary?
                let osaScript = OSAScript(source: finalCommand)
                if let descriptor = osaScript.executeAndReturnError(&error) {
                    if let outputString = descriptor.stringValue {
                        print(outputString)
                        continuation.resume(returning: outputString)
                    } else if error != nil {
                        print("error:\(String(describing: error!))")
                        continuation.resume(throwing: SwitchError.ScriptFailed)
                    } else {
                        continuation.resume(returning: "")
                    }
                } else {
                    continuation.resume(throwing: SwitchError.ScriptFailed)
                }
            }
        }
    }

    public func appendingPathComponent(string: String...) -> String {
        var result = self
        for s in string {
            result += "/\(s)"
        }
        return result
    }

    public func convertMacAdrress() -> String {
        let upperCase = self.uppercased()
        return upperCase.replacingOccurrences(of: "-", with: ":")
    }

}
