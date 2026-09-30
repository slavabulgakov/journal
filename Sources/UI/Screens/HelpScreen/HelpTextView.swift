import SwiftUI

struct HelpTextView: View {
    let url: URL
    let title: String
    var fetch: (URL) async throws -> Data = URLSession.data

    var body: some View {
        LoadableContent(
            isEmpty: \.characters.isEmpty,
            load: load
        ) { text in
            ScrollView { Text(text).padding() }
        }
        .navigationTitle(title)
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
        title: "",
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
        title: "",
        fetch: { _ in throw URLError(.notConnectedToInternet) }
    )
}

#Preview("Slow load") {
    HelpTextView(
        url: URL(string: "https://example.com")!,
        title: "",
        fetch: { _ in
            try await Task.sleep(for: .seconds(20))
            return "Loaded after a delay.".data(using: .utf8)!
        }
    )
}
#endif
