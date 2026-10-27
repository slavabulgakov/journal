import UIKit

extension UIApplication {
    var journal: UIApplication.Journal { .init(context: self) }

    struct Journal {
        var context: UIApplication

        @MainActor
        func open(_ url: URL) async throws(JournalError) {
            let success = await context.open(url)
            if !success {
                let urlString = "\(url)"
                throw .expected("Failed to open URL: `\(urlString)`. Probably the target app is not installed.")
            }
        }
    }
}
