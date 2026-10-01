import SwiftUI

struct HelpButton: View {
    @State var displayHelp = false
    var tag: Help.Tag?
    var analytics: AnalyticsManagerProtocol

    var body: some View {
        Button("Help", systemImage: "questionmark.circle") {
            analytics.track(HelpTracking.Event.buttonClicked(tag: tag))
            displayHelp = true
        }
        .sheet(isPresented: $displayHelp) {
            HelpScreen(analytics: analytics, tag: tag)
        }
    }
}
