import SwiftUI

struct HelpTextView: View {
    let url: URL
    let topic: Help.Topic
    let baseURL: URL = Constants.cloudflareR2
    @Environment(\.analytics) private var analytics
    @State private var internalDestination: HelpLinkDestination?
    var fetch: (URL) async throws -> Data = URLSession.data

    var body: some View {
        LoadableContent(
            isEmpty: \.characters.isEmpty,
            load: load
        ) { text in
            ScrollView { Text(text).padding() }
        }
        .environment(\.openURL, OpenURLAction { url in
            open(url)
        })
        .navigationDestination(item: $internalDestination) { destination in
            destinationView(for: destination)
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

    private func open(_ url: URL) -> OpenURLAction.Result {
        if let destination = HelpLinkDestination(url: url) {
            internalDestination = destination
            return .handled
        }
        if url.path.hasPrefix("help/"), url.host == nil {
            return .discarded
        }
        return .systemAction(url)
    }

    @ViewBuilder
    private func destinationView(for destination: HelpLinkDestination) -> some View {
        let topic = destination.topic
        switch topic.kind {
        case .video(let path):
            HelpVideoView(topic: topic, videoURL: baseURL.appending(path: path))
                .ignoresSafeArea(edges: .bottom)
        case .text(let path):
            HelpTextView(url: baseURL.appending(path: path), topic: topic)
        }
    }
}

private struct HelpLinkDestination: Identifiable {
    let id: String
    let topic: Help.Topic

    init?(url: URL) {
        guard let type = url.scheme.flatMap(HelpLinkType.init(rawValue:)),
              !url.path.isEmpty else {
            return nil
        }
        let path = url.path.trimmingPrefix("/")
        guard !path.isEmpty else { return nil }
        let title = URL(filePath: path)
            .deletingPathExtension()
            .lastPathComponent
            .replacingOccurrences(of: "-", with: " ")
            .capitalized
        id = "\(type.rawValue):\(path)"
        topic = Help.Topic(
            id: id,
            tags: [],
            title: title,
            icon: nil,
            kind: type.kind(path: path)
        )
    }
}

private enum HelpLinkType: String {
    case video
    case text

    func kind(path: String) -> Help.Topic.Kind {
        switch self {
        case .video: .video(path: path)
        case .text: .text(path: path)
        }
    }
}

#if DEBUG
private final class MockAnalyticsManager: AnalyticsManagerProtocol {
    func track(_ tracker: any TrackingEvent...) {}
}

#Preview("Success") {
    HelpTextView(
        url: URL(string: "https://example.com")!,
        topic: .init(id: "about", tags: [], title: "About", icon: nil, kind: .text(path: "")),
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
        topic: .init(id: "about", tags: [], title: "About", icon: nil, kind: .text(path: "")),
        fetch: { _ in throw JournalError.expected("") }
    )
    .environment(\.analytics, MockAnalyticsManager())
}

#Preview("Slow load") {
    HelpTextView(
        url: URL(string: "https://example.com")!,
        topic: .init(id: "about", tags: [], title: "About", icon: nil, kind: .text(path: "")),
        fetch: { _ in
            try await Task.sleep(for: .seconds(20))
            return "Loaded after a delay.".data(using: .utf8)!
        }
    )
    .environment(\.analytics, MockAnalyticsManager())
}
#endif
