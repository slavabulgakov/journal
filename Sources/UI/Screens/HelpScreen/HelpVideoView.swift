import SwiftUI
import AVKit

struct HelpVideoView: View {
    let topic: Help.Topic
    let videoURL: URL
    @Environment(\.analytics) private var analytics
    @State private var player: AVPlayer?

    var body: some View {
        VideoPlayer(player: player)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Text(topic.title)
                        .bold()
                        .multilineTextAlignment(.center)
                        .lineLimit(2)
                        .fixedSize(horizontal: false, vertical: true)
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        reload()
                    } label: {
                        Image(systemName: "arrow.clockwise")
                    }
                    .accessibilityLabel("Refresh")
                }
            }
            .ignoresSafeArea(edges: [.bottom])
            .task {
                reload()
            }
            .onAppear {
                analytics.track(HelpTracking.Event.contentViewed(topicID: topic.id))
            }
            .onDisappear {
                player?.pause()
            }
    }

    private func reload() {
        player?.pause()
        let newPlayer = AVPlayer(url: videoURL)
        player = newPlayer
        newPlayer.play()
    }
}
