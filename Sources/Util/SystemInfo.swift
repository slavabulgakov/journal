import UIKit

struct SystemInfo: Encodable {
    var appVersion: String
    
    // periphery:ignore
    var deviceName: String

    // periphery:ignore
    var deviceOS: String

    // periphery:ignore
    var deviceOSVersion: String

    // periphery:ignore
    var userLocale: String

    // periphery:ignore
    var deviceTime: String

    @MainActor
    init() {
        let device = UIDevice.current
        deviceName = device.name
        deviceOS = device.systemName
        deviceOSVersion = device.systemVersion
        userLocale = Locale.current.description
        deviceTime = DateFormatter.ddMMyyHHmmssSSSS.string(from: .now)
        appVersion = Self.appVersion
    }

    private static var appVersion: String {
        let version = Self.infoValue(Bundle.main.infoDictionary, key: "CFBundleShortVersionString")
        let build = Self.infoValue(Bundle.main.infoDictionary, key: "CFBundleVersion")
        return "\(version) (\(build))"
    }

    private static func infoValue(_ infoDict: [String: Any]?, key: String) -> String {
        infoDict?[key] as? String ?? "unknown"
    }
}
