import SwiftUI

struct HelpButton: View {
    @State var displayHelp = false
    var tag: Help.Tag?

    var body: some View {
        Button("Help", systemImage: "questionmark.circle", action: { displayHelp = true })
            .sheet(isPresented: $displayHelp) {
                HelpScreen(tag: tag)
            }
    }
}
