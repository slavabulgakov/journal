import UIKit

extension UIApplication {
    var journal: UIApplication.Journal { .init(context: self) }

    struct Journal {
        var context: UIApplication

        @MainActor
        func open(_ url: URL) async throws(JournalError) {
            let success = await context.open(url)
            if !success {
                throw .expected(localizedDescription: "Failed to open URL: `\(url)`. Probably the target app is not installed.")
            }
        }
    }
}
