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
            .navigationTitle(topic.title)
            .navigationBarTitleDisplayMode(.inline)
            .onAppear {
                player.play()
                analytics.track(HelpTracking.Event.contentViewed(topicID: topic.id))
            }
    }
}
