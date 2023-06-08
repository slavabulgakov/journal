import Foundation

#if DEBUG
let dateFormatter = {
    let d = DateFormatter()
    d.dateFormat = "yy-MM-dd HH:mm:ss SSSS"
    return d
}()

enum LogType {
    case debug
    case error
    
    var prefix: String {
        switch self {
        case .debug:
            return ""
        case .error:
            return "🔴"
        }
    }
}
#endif

func log(log: String = "", path: String = #file, function: String = #function, type: LogType = .debug) {
    #if DEBUG
    let file = path.split(separator: "/").map(String.init).last ?? path
    let date = Date()
    if log.isEmpty {
        print("\(type.prefix) BSM: #: \(dateFormatter.string(from: date)), #: \(file), #: \(function)")
    } else {
        print("\(type.prefix) BSM: #: \(dateFormatter.string(from: date)), #: \(file), #: \(function), #: \(log)")
    }
    #endif
}
