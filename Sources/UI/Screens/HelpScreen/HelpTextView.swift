import SwiftUI

struct HelpTextView: View {
    let url: URL
    let topic: Help.Topic
    var analytics: AnalyticsManagerProtocol
    var fetch: (URL) async throws -> Data = URLSession.data

    var body: some View {
        LoadableContent(
            isEmpty: \.characters.isEmpty,
            load: load
        ) { text in
            ScrollView { Text(text).padding() }
        }
        .navigationTitle(topic.title)
        .onAppear {
            analytics.track(HelpTracking.Event.contentViewed(topicID: topic.id))
        }
    }

    private func load() async throws -> AttributedString {
        let data = try await fetch(url)
        let text = try String(data: data, encoding: .utf8).unwrap()
        return try AttributedString(
            markdown: text,
            options: .init(interpretedSyntax: .inlineOnlyPreservingWhitespace)
        )
    }
}

#if DEBUG
#Preview("Success") {
    HelpTextView(
        url: URL(string: "https://example.com")!,
        topic: .init(id: "about", tags: [], title: "About", icon: nil, kind: .text(path: "")),
        analytics: MockAnalyticsManager(),
        fetch: { _ in
            """
            # Journal

            This is a [link](https://google.com)

            Journal is a native iOS journaling application built with **SwiftUI**, **UIKit** and **Core Data**.
            """.data(using: .utf8)!
        }
    )
}

#Preview("Network error") {
    HelpTextView(
        url: URL(string: "https://example.com")!,
        topic: .init(id: "about", tags: [], title: "About", icon: nil, kind: .text(path: "")),
        analytics: MockAnalyticsManager(),
        fetch: { _ in throw JournalError.expected(localizedDescription: "") }
    )
}

#Preview("Slow load") {
    HelpTextView(
        url: URL(string: "https://example.com")!,
        topic: .init(id: "about", tags: [], title: "About", icon: nil, kind: .text(path: "")),
        analytics: MockAnalyticsManager(),
        fetch: { _ in
            try await Task.sleep(for: .seconds(20))
            return "Loaded after a delay.".data(using: .utf8)!
        }
    )
}
#endif
