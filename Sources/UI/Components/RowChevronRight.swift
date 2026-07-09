import SwiftUI

struct RowChevronRight: View {
    var body: some View {
        Image(systemName: "chevron.right")
            .foregroundStyle(Color(.secondaryLabel))
            .accessibilityHidden(true)
    }
}
