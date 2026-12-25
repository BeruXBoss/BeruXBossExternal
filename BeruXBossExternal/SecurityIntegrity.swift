import Foundation
import CryptoKit

/// Defensive integrity check for this prototype's bundled simulation policy.
/// This is not an anti-cheat bypass or a guarantee against account bans.
enum SecurityIntegrity {
    static let expectedBundleIdentifier = "com.beruxboss.external.prototype"
    static let expectedPolicySHA256 = "0efbaa575eabb75be32a3cef94a374ffaff60333fd3778fdbb3bce43f15dcf69"

    static func verify() -> IntegrityReport {
        guard Bundle.main.bundleIdentifier == expectedBundleIdentifier else {
            return IntegrityReport(isValid: false, message: "Bundle identifier mismatch")
        }

        guard let url = Bundle.main.url(forResource: "security-policy", withExtension: "json"),
              let data = try? Data(contentsOf: url) else {
            return IntegrityReport(isValid: false, message: "Security policy missing")
        }

        let actual = SHA256.hash(data: data).map { String(format: "%02x", $0) }.joined()
        guard actual == expectedPolicySHA256 else {
            return IntegrityReport(isValid: false, message: "Bundled policy integrity check failed")
        }

        guard
            let object = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
            object["mode"] as? String == "simulation",
            object["gameConnection"] as? Bool == false,
            object["memoryAccess"] as? Bool == false,
            object["processInjection"] as? Bool == false
        else {
            return IntegrityReport(isValid: false, message: "Unexpected security policy values")
        }

        return IntegrityReport(isValid: true, message: "Integrity checks passed")
    }
}

struct IntegrityReport {
    let isValid: Bool
    let message: String
}
