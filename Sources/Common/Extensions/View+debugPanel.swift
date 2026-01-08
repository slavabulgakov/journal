import SwiftUI

extension View {
    private var count: Int {
#if DEBUG
        2
#else
        20
#endif
    }

    func debugPanelGesture() -> some View {
        onTapGesture(count: count) {
            NotificationCenter.default.post(name: .debugPanelHasActivated, object: nil)
        }
    }
}
