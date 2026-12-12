import SwiftUI

struct MapSnapshotView: View {
    typealias Loader = (_ size: CGSize, _ scale: CGFloat, _ isDark: Bool) async throws -> UIImage
    var height: CGFloat = 140
    let load: Loader

    @Environment(\.displayScale) private var displayScale
    @Environment(\.colorScheme) private var colorScheme
    @State private var image: UIImage?

    var body: some View {
        GeometryReader { proxy in
            ZStack {
                if let image {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFill()
                        .overlay {
                            Image(systemName: "mappin.circle.fill")
                                .font(.title)
                                .foregroundStyle(.red, .white)
                        }
                        .transition(.opacity)
                } else {
                    Rectangle().fill(Color(.secondarySystemFill))
                        .overlay { ProgressView() }
                }
            }
            .frame(width: proxy.size.width, height: height)
            .task(id: TaskID(width: Int(proxy.size.width), isDark: colorScheme == .dark)) {
                await load(width: proxy.size.width)
            }
        }
        .frame(height: height)
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    private struct TaskID: Hashable {
        let width: Int
        let isDark: Bool
    }

    private func load(width: CGFloat) async {
        guard width > 0 else { return }
        do {
            let result = try await load(CGSize(width: width.rounded(), height: height), displayScale, colorScheme == .dark)
            withAnimation(.easeIn(duration: 0.2)) { image = result }
        } catch is CancellationError {
            // ячейка исчезла, ничего делать не нужно
        } catch {
            // можно показать плейсхолдер с ошибкой или оставить как есть
        }
    }
}
