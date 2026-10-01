import SwiftUI

struct HelpScreen: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.locale) private var locale
    private let baseURL = URL(string: "https://journal.slavabulgakov.workers.dev")!
    private var languageCode: String { locale.language.languageCode?.identifier ?? "en" }

    var analytics: AnalyticsManagerProtocol
    var tag: Help.Tag?
    var fetch: (URL) async throws -> Data = URLSession.data

    var body: some View {
        NavigationStack {
            LoadableContent(
                isEmpty: \.isEmpty,
                load: loadSections
            ) { sections in
                List(sections) { section in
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
                    if let topic = sections.lazy.flatMap(\.topics).first(where: { $0.id == id }) {
                        destination(for: topic)
                    }
                }
            }
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Close", systemImage: "xmark") { dismiss() }
                }
            }
            .navigationTitle("Help")
            .onAppear {
                analytics.track(HelpTracking.screen)
            }
        }
    }

    private func loadSections() async throws -> [Help.Section] {
        let url = baseURL.appendingPathComponent("help/v1/texts/\(languageCode)/menu.json")
        let data = try await fetch(url)
        let help = try JSONDecoder().journal.decode(Help.self, from: data)
        return help.sections.compactMap { section in
            let topics = section.topics.filter {
                $0.tags.isEmpty || tag.map($0.tags.contains) ?? true
            }
            guard !topics.isEmpty else { return nil }
            return Help.Section(
                id: section.id,
                header: section.header,
                footer: section.footer,
                topics: topics
            )
        }
    }

    @ViewBuilder
    private func destination(for topic: Help.Topic) -> some View {
        switch topic.kind {
        case .video(let path):
            HelpVideoView(topic: topic, videoURL: baseURL.appending(path: path), analytics: analytics)
                .ignoresSafeArea(edges: .bottom)
        case .text(let path):
            HelpTextView(url: baseURL.appending(path: path), topic: topic, analytics: analytics)
        }
    }
}

#if DEBUG
#Preview("Success") {
    HelpScreen(analytics: MockAnalyticsManager(), tag: nil, fetch: { _ in
        """
        {
          "sections": [
            {
              "id": "main",
              "header": "",
              "footer": "",
              "topics": [
                {
                  "id": "add-note",
                  "tags": ["notes"],
                  "title": "How to add a note",
                  "icon": "document.badge.plus",
                  "kind": {
                    "video": {
                      "path": "help/v1/videos/add-note.mov"
                    }
                  }
                }
              ]
            }
          ]
        }
        """
            .data(using: .utf8)!
    })
}

#Preview("Network error") {
    HelpScreen(analytics: MockAnalyticsManager(), tag: nil, fetch: { _ in
        throw JournalError.expected(localizedDescription: "")
    })
}

#Preview("Slow load") {
    HelpScreen(analytics: MockAnalyticsManager(), tag: nil, fetch: { _ in
        try await Task.sleep(for: .seconds(20))
        return """
        {
          "sections": [
            {
              "id": "main",
              "header": "",
              "footer": "",
              "topics": [
                {
                  "id": "add-note",
                  "tags": ["notes"],
                  "title": "How to add a note",
                  "icon": "document.badge.plus",
                  "kind": {
                    "video": {
                      "path": "help/v1/videos/add-note.mov"
                    }
                  }
                }
              ]
            }
          ]
        }
        """
            .data(using: .utf8)!
    })
}
#endif
