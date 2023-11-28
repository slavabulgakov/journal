import Foundation
import os.log

let dateFormatter = {
    let d = DateFormatter()
    d.dateFormat = "dd-MM-yy HH:mm:ss SSSS"
    return d
}()

extension Logger {
    static let logger = Logger(subsystem: "Journal", category: "Journal")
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

func log(log: String = "", path: String = #file, line: Int = #line, function: String = #function, type: LogType = .debug) {
    let file = path.split(separator: "/").map(String.init).last ?? path
    var message = "BSM\(type.prefix) => \(dateFormatter.string(from: Date())), `\(function)@\(file):\(line)`"
    if !log.isEmpty {
        message += ", reason: `\(log)`"
    }
    switch type {
    case .debug:
        Logger.logger.debug("\(message)")
    case .error:
        Logger.logger.critical("\(message)")
        assertionFailure(message)
    }
}
