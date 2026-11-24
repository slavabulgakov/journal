import SwiftUI
import AVKit

struct HelpVideoView: View {
    let topic: Help.Topic
    @Environment(\.analytics) private var analytics
    @State private var player: AVPlayer

    init(topic: Help.Topic, videoURL: URL) {
        self.topic = topic
        _player = State(wrappedValue: AVPlayer(url: videoURL))
    }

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
            }
            .ignoresSafeArea(edges: [.bottom])
            .onAppear {
                player.play()
                analytics.track(HelpTracking.Event.contentViewed(topicID: topic.id))
            }
    }
}
