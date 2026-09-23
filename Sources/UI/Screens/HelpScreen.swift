import AVKit
import SwiftUI

private struct HelpTopic: Identifiable, Decodable {
    let id: String
    let title: String
    let videoURL: URL
}

struct HelpScreen: View {
    @State private var topics: [HelpTopic] = []
    @State private var isLoading = true
    @State private var loadError: String?

    private let manifestURL = URL(string: "https://pub-50cd04565b244ca7b4c4cf9cd0d35735.r2.dev/help-manifest.json")!

    var body: some View {
        Group {
            if isLoading {
                ProgressView()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else if let error = loadError {
                ContentUnavailableView("Unable to Load Help", systemImage: "exclamationmark.triangle", description: Text(error))
            } else if topics.isEmpty {
                ContentUnavailableView("No Topics", systemImage: "questionmark.circle")
            } else {
                List(topics) { topic in
                    NavigationLink(value: topic.videoURL) {
                        Text(topic.title)
                    }
                }
                .navigationDestination(for: URL.self) { url in
                    VideoPlayer(player: AVPlayer(url: url))
                        .ignoresSafeArea()
                }
            }
        }
        .navigationTitle("Help")
        .task {
            await loadManifest()
        }
    }

    private func loadManifest() async {
        do {
            let (data, _) = try await URLSession.shared.data(from: manifestURL)
            let decoded = try JSONDecoder().decode([HelpTopic].self, from: data)
            topics = decoded
        } catch is URLError {
            loadError = "Could not connect to the server. Please check your internet connection and try again."
        } catch is DecodingError {
            loadError = "Help content is currently unavailable. Please try again later."
        } catch {
            loadError = "An unexpected error occurred. Please try again later."
        }
        isLoading = false
    }
}

