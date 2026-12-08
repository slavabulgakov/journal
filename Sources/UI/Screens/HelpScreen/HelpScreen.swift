import SwiftUI

struct HelpScreen: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.locale) private var locale
    @Environment(\.analytics) private var analytics
    @Environment(\.helpTag) private var tag
    @State private var navigationStackPath = [String]()
    private let cloudflareR2 = Constants.cloudflareR2
    private var languageCode: String { locale.language.languageCode?.identifier ?? "en" }

    var fetch: (URL) async throws -> Data = URLSession.data

    var body: some View {
        NavigationStack(path: $navigationStackPath) {
            LoadableContent(
                isEmpty: \.sections.isEmpty,
                load: loadContent
            ) { content in
                List(content.sections) { section in
                    Section {
                        ForEach(section.topics) { topic in
                            NavigationLink(value: topic.id) {
                                if let icon = topic.icon {
                                    Label(topic.title, systemImage: icon)
                                } else {
                                    Text(topic.title)
                                }
                            }
                        }
                    } header: {
                        if !section.header.isEmpty {
                            Text(section.header)
                        }
                    } footer: {
                        if !section.footer.isEmpty {
                            Text(section.footer)
                        }
                    }
                }
                .foregroundStyle(Color(.label))
                .navigationDestination(for: String.self) { id in
                    if let topic = content.topics.first(where: { $0.id == id }) {
                        destination(for: topic)
                    } else {
                        ContentUnavailableView("No Content", systemImage: "questionmark.circle")
                    }
                }
            }
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close", systemImage: "xmark") { dismiss() }
                }
            }
            .navigationTitle("Help")
            .onAppear {
                analytics.track(HelpTracking.screen)
            }
        }
    }

    private func loadContent() async throws -> Content {
        let url = cloudflareR2.appendingPathComponent("help/v1/texts/\(languageCode)/manifest.json")
        let data = try await fetch(url)
        let help = try JSONDecoder().journal.decode(Help.self, from: data)
        let topicsByID = Dictionary(help.topics.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
        var sections = help.sections.compactMap { section -> Content.Section? in
            let topics = section
                .topics
                .compactMap { menuTopic in
                    if let topic = topicsByID[menuTopic.id], menuTopic.tags.isEmpty || tag.map(menuTopic.tags.contains) ?? true {
                        return topic
                    }
                    return nil
                }
            guard !topics.isEmpty else { return nil }
            return Content.Section(
                id: section.id,
                header: section.header,
                footer: section.footer,
                topics: topics
            )
        }
        if tag == nil, let first = sections.first {
            sections = [
                Content.Section(
                    id: first.id,
                    header: "",
                    footer: "",
                    topics: sections.flatMap(\.topics)
                )
            ]
        }
        return Content(sections: sections, topics: help.topics)
    }

    @ViewBuilder
    private func destination(for topic: Help.Topic) -> some View {
        switch topic.kind {
        case .video(let path):
            HelpVideoView(topic: topic, videoURL: cloudflareR2.appending(path: path))
        case .text(let path):
            HelpTextView(url: cloudflareR2.appending(path: path), topic: topic, navigationStackPath: $navigationStackPath)
        }
    }

    struct Content {
        let sections: [Section]
        let topics: [Help.Topic]

        struct Section: Identifiable {
            let id: String
            let header: String
            let footer: String
            let topics: [Help.Topic]
        }
    }
}

extension EnvironmentValues {
    @Entry
    var helpTag: Help.Tag?
}

#if DEBUG
private let json =
        """
        {
          "topics": [
            {
              "id": "add-note",
              "title": "How to add a note",
              "icon": "document.badge.plus",
              "kind": {
                "video": {
                  "path": "help/v1/videos/add-note.mov"
                }
              }
            }
          ],
          "sections": [
            {
              "id": "main",
              "header": "",
              "footer": "",
              "topics": [
                {
                  "id": "add-note",
                  "tags": [
                    "notes"
                  ]
                }
              ]
            }
          ]
        }
        """
    .data(using: .utf8)!

private final class MockAnalyticsManager: AnalyticsManagerProtocol {
    func track(_ tracker: any TrackingEvent...) {}
}

#Preview("Success") {
    HelpScreen(fetch: { _ in json })
        .environment(\.analytics, MockAnalyticsManager())
}

#Preview("Network error") {
    HelpScreen(fetch: { _ in
        throw JournalError.expected("")
    })
    .environment(\.analytics, MockAnalyticsManager())
}

#Preview("Slow load") {
    HelpScreen(fetch: { _ in
        try await Task.sleep(for: .seconds(20))
        return json
    })
    .environment(\.analytics, MockAnalyticsManager())
}
#endif
