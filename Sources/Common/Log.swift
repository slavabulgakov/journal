import Foundation
import os.log

private let dateFormatter = {
    let d = DateFormatter()
    d.dateFormat = "dd-MM-yy HH:mm:ss SSSS"
    return d
}()

extension Logger {
#if swift(>=6.0)
    #warning("Reevaluate whether this decoration is necessary.")
#endif
    nonisolated(unsafe) static let logger = Logger(subsystem: "Journal", category: "Journal")
}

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

func log(log: String? = nil, path: String = #file, line: Int = #line, function: String = #function, type: LogType = .debug) {
    struct Log: Encodable {
        let date: String
        let place: String
        let message: String?
    }
    let file = path.split(separator: "/").map(String.init).last ?? path
    let log = Log(date: dateFormatter.string(from: .now), place: "\(function)@\(file):\(line)", message: log)
    let encoder = JSONEncoder()
    encoder.outputFormatting = .prettyPrinted
    let json = String(data: try! encoder.encode(log), encoding: .utf8)!
    let message = "BSM\(type.prefix) => \(json)"
    switch type {
    case .debug:
        Logger.logger.debug("\(message)")
    case .error:
        Logger.logger.critical("\(message)")
        assertionFailure(message)
    }
}

func log(_ items: Any..., path: String = #file, line: Int = #line, function: String = #function, type: LogType = .debug) {
    let text = items.map({ "\($0)" }).joined(separator: ", ").replacingOccurrences(of: "\"", with: "'")
    log(log: text, path: path, line: line, function: function, type: type)
}

func assert(_ expression: Bool,
                   _ message: @autoclosure () -> String = "",
            path: String = #file, line: Int = #line, function: String = #function) {
    if !expression {
        log(log: message(), path: path, line: line, function: function, type: .error)
    }
}
