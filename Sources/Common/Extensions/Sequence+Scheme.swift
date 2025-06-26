import Foundation

extension Dictionary where Key == String, Value == ActionLink.Scheme {
    var variables: Set<String> {
        Set(flatMap(\.value.urlPattern.variables))
    }
}
