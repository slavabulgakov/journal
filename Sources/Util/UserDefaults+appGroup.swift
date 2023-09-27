import Foundation
extension UserDefaults {
    static var appGroup: UserDefaults = {
        guard let defaults = UserDefaults(suiteName: Constants.appGroupIdentifier) else {
            fatalError("Cannot create UserDefaults with appGroupIdentifier")
        }
        return defaults
    }()
}
