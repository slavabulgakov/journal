import os.log
#if !DEBUG
import Sentry
#endif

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

func log(log: String? = nil, path: String = #file, line: Int = #line, function: String = #function, type: LogType = .debug) {
    struct Log: CustomStringConvertible {
        var description: String {
            var parts = ["\(date)"]
            if !Constants.hideLogPlace {
                parts.append("📍\(place)")
            }
            parts.append(">")
            parts.append("\(message ?? "No message")")
            return parts.joined(separator: " ")
        }

        let date: String
        let place: String
        let message: String?
    }
    let file = path.split(separator: "/").map(String.init).last ?? path
    let log = Log(date: dateFormatter.string(from: .now), place: "\(function)@\(file):\(line)", message: log)
    let message = "BSM\(type.prefix) > \(log)"
    switch type {
    case .debug:
        Logger.logger.debug("\(message)")
        #if !DEBUG
        let crumb = Breadcrumb()
        crumb.level = .debug
        crumb.message = message
        SentrySDK.addBreadcrumb(crumb)
        #endif
    case .error:
        Logger.logger.critical("\(message)")
        assertionFailure(message)
        #if !DEBUG
        SentrySDK.capture(message: message)
        #endif
    }
}

func log(_ error: JournalError) {
    let type: LogType = switch error {
    case .unexpected:
            .error
    case .expected:
            .debug
    }
    log(log: "\(error)", type: type)
}

func assert2(_ condition: @autoclosure () -> Bool, _ message: @autoclosure () -> String = "", path: String = #file, line: Int = #line, function: String = #function) {
    if !condition() {
        log(.unexpected(reason: message(), path: path, line: line, function: function))
    }
}
