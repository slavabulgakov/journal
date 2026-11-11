import SwiftUI

struct HelpTextView: View {
    let url: URL
    let topic: Help.Topic
    @Binding var navigationStackPath: [String]
    @Environment(\.analytics) private var analytics
    var fetch: (URL) async throws -> Data = URLSession.data

    var body: some View {
        LoadableContent(
            isEmpty: \.characters.isEmpty,
            load: load
        ) { text in
            ScrollView { Text(text).padding() }
        }
        .environment(\.openURL, OpenURLAction(handler: open(url:)))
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

    private func open(url: URL) -> OpenURLAction.Result {
        guard url.scheme == Constants.appScheme else {
            return .systemAction(url)
        }
        if url.host() == "help", url.pathComponents.prefix(2) == ["/", "topic"] {
            navigationStackPath.append(url.lastPathComponent)
            return .handled
        }
        return .discarded
    }
}

#if DEBUG
private final class MockAnalyticsManager: AnalyticsManagerProtocol {
    func track(_ tracker: any TrackingEvent...) {}
}

#Preview("Success") {
    HelpTextView(
        url: URL(string: "https://example.com")!,
        topic: .init(id: "about", tags: [], title: "About", icon: nil, kind: .text(path: "")), navigationStackPath: .constant([]),
        fetch: { _ in
            """
            # Journal

            This is a [link](https://google.com)

            Journal is a native iOS journaling application built with **SwiftUI**, **UIKit** and **Core Data**.
            """.data(using: .utf8)!
        }
    )
    .environment(\.analytics, MockAnalyticsManager())
}

#Preview("Network error") {
    HelpTextView(
        url: URL(string: "https://example.com")!,
        topic: .init(id: "about", tags: [], title: "About", icon: nil, kind: .text(path: "")), navigationStackPath: .constant([]),
        fetch: { _ in throw JournalError.expected("") }
    )
    .environment(\.analytics, MockAnalyticsManager())
}

#Preview("Slow load") {
    HelpTextView(
        url: URL(string: "https://example.com")!,
        topic: .init(id: "about", tags: [], title: "About", icon: nil, kind: .text(path: "")), navigationStackPath: .constant([]),
        fetch: { _ in
            try await Task.sleep(for: .seconds(20))
            return "Loaded after a delay.".data(using: .utf8)!
        }
    )
    .environment(\.analytics, MockAnalyticsManager())
}
#endif
