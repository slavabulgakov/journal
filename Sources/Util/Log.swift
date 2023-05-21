import Foundation

#if DEBUG
let dateFormatter = {
    let d = DateFormatter()
    d.dateFormat = "yy-MM-dd HH:mm:ss SSSS"
    return d
}()
#endif

func log(log: String = "", path: String = #file, function: String = #function) {
    #if DEBUG
    let file = path.split(separator: "/").map(String.init).last ?? path
    let date = Date()
    if log.isEmpty {
        print("BSM: #: \(dateFormatter.string(from: date)), #: \(file), #: \(function)")
    } else {
        print("BSM: #: \(dateFormatter.string(from: date)), #: \(file), #: \(function), #: \(log)")
    }
    #endif
}
