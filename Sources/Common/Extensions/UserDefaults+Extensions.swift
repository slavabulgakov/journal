import Foundation

extension UserDefaults {
    
    // Shared between a host app and its app extension in app group
    static var appGroup: UserDefaults  {
        guard let defaults = UserDefaults(suiteName: Constants.appGroupIdentifier) else {
            fatalError("Cannot create UserDefaults with appGroupIdentifier")
        }
        return defaults
    }

    func registerDefaults() {
        register(defaults: [Constants.isShakeToFeedbackEnabled: true])
    }
}
