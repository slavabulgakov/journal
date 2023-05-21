import SwiftUI

struct ListItemView<T: ListItem>: View {
    @ObservedObject var item: T
    private let systemImage: String?
    private let tap: (T) -> Void

    init(item: T, systemImage: String?, tap: @escaping (T) -> Void) {
        self.systemImage = systemImage
        self.tap = tap
        self.item = item
    }

    var body: some View {
        if let systemImage = systemImage {
            Button(action: { tap(item) }, label: { Label(item.title, systemImage: systemImage)})
        } else {
            Button(item.title, action: { tap(item) })
        }
    }
}
