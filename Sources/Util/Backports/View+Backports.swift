import SwiftUI

extension View {
    var backports: Backports<Self> {
        .init(original: self)
    }
}
