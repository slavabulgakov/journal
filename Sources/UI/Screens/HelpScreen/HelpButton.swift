import SwiftUI

struct HelpButton: View {
    @Binding var displayHelp: Bool
    @Environment(\.analytics) private var analytics
    @Environment(\.helpTag) private var helpTag

    var body: some View {
        Button("Help", systemImage: "questionmark.circle") {
            displayHelp = true
            analytics.track(HelpTracking.Event.buttonClicked(tag: helpTag))
        }
    }
}
