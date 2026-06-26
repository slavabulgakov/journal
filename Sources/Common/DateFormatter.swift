import Foundation

extension DateFormatter {
    static let ddMMyyHHmmssSSSS = {
        let d = DateFormatter()
        d.dateFormat = "dd-MM-yy HH:mm:ss SSSS"
        return d
    }()

    static let HHmm = {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"
        return formatter
    }()

    static let EEEE = {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEEE"
        return formatter
    }()

    static let ddMMyyyy = {
        let formatter = DateFormatter()
        formatter.dateFormat = "dd.MM.yyyy"
        return formatter
    }()
}
