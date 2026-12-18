import SwiftUI

struct LeftAlignedMapSnapshotView: View {
    typealias SnapshotLoader = (_ size: CGSize, _ scale: CGFloat, _ isDark: Bool) async throws -> UIImage

    var height: CGFloat = 140
    /// Цвет, в который «перетекает» карта сверху. По умолчанию совпадает с фоном ячейки
    var gradientColor: Color = Color(.secondarySystemGroupedBackground)
    var reloadID: String? = nil
    let loadSnapshot: SnapshotLoader

    @Environment(\.displayScale) private var displayScale
    @Environment(\.colorScheme) private var colorScheme
    @State private var image: UIImage?
    @State private var address: String?

    var body: some View {
        GeometryReader { proxy in
            ZStack(alignment: .top) {
                MapGridPlaceholder()

                if let image {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFill()
                        .frame(width: proxy.size.width, height: height)
                        .clipped()
                        .overlay {
                                // Только в светлой теме; в тёмной карта и так контрастна
                                Color.black.opacity(colorScheme == .light ? 0.08 : 0)
                            }
                        .overlay {
                            Image(systemName: "mappin.circle.fill")
                                .font(.title)
                                .foregroundStyle(.red, .white)
                                .position(x: proxy.size.width * MapSnapshotLayout.pinX,
                                          y: height / 2)
                        }
                        .transition(.opacity)
                }
            }
            .frame(width: proxy.size.width, height: height)
            .overlay(
                Rectangle()
                    .fill(.thinMaterial)
                    .mask(
                        LinearGradient(
                            stops: [
                                .init(color: .black, location: 0),
                                .init(color: .black.opacity(0.8), location: 0.55),
                                .init(color: .clear, location: 1)
                            ],
                            startPoint: .trailing,
                            endPoint: .center
                        )
                    )
            )
            .task(id: TaskID(width: Int(proxy.size.width), isDark: colorScheme == .dark, reloadID: reloadID)) {
                if reloadID != nil {
                    do {
                        try await Task.sleep(nanoseconds: 300_000_000)
                    } catch {
                        return
                    }
                }
                await loadImage(width: proxy.size.width)
            }
        }
        .frame(height: height)
    }

    private struct TaskID: Hashable {
        let width: Int
        let isDark: Bool
        let reloadID: String?
    }

    private func loadImage(width: CGFloat) async {
        guard width > 0 else { return }
        do {
            let result = try await loadSnapshot(
                CGSize(width: width.rounded(), height: height),
                displayScale,
                colorScheme == .dark
            )
            withAnimation(.easeIn(duration: 0.2)) { image = result }
        } catch {
            // отмена или ошибка сети: остаётся плейсхолдер
        }
    }
}
