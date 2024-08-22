import Foundation

extension URL {
    var isValid: Bool {
        scheme == "http" || scheme == "https"
    }
}
