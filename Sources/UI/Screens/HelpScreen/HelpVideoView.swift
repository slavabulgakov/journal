import SwiftUI
import AVKit

struct HelpVideoView: View {
    let topic: Help.Topic
    let videoURL: URL
    var analytics: AnalyticsManagerProtocol
    @State private var player: AVPlayer

    init(topic: Help.Topic, videoURL: URL, analytics: AnalyticsManagerProtocol) {
        self.topic = topic
        self.videoURL = videoURL
        self.analytics = analytics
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
