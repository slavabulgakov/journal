import UIKit

struct SystemInfo: Encodable {
    var deviceName: String
    var deviceOS: String
    var deviceOSVersion: String
    var userLocale: String
    var deviceTime: String
    var appVersion: String

    @MainActor
    init() {
        let device = UIDevice.current
        deviceName = device.name
        deviceOS = device.systemName
        deviceOSVersion = device.systemVersion
        userLocale = Locale.current.description
        deviceTime = dateFormatter.string(from: .now)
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
