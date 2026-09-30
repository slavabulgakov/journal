import SwiftUI
import AVKit

struct HelpVideoView: View {
    let title: String
    let videoURL: URL
    @State private var player: AVPlayer

    init(title: String, videoURL: URL) {
        self.title = title
        self.videoURL = videoURL
        _player = State(wrappedValue: AVPlayer(url: videoURL))
    }

    var body: some View {
        VideoPlayer(player: player)
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .onAppear {
                player.play()
            }
    }
}
