import Foundation

extension FormatStyle where Self == Date.FormatStyle {
    static var full: Date.FormatStyle {
        .init(date: .complete, time: .standard)
    }
}
