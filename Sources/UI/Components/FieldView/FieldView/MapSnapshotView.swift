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
                MapGridPlaceholder()

                if let image {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFill()
                        .transition(.opacity)
                        .overlay {
                            Color.black.opacity(colorScheme == .light ? 0.08 : 0)
                        }
                }
            }
            .overlay {
                Image(systemName: "mappin.circle.fill")
                    .font(.title)
                    .foregroundStyle(.red, .white)
            }
            .frame(width: proxy.size.width, height: height)
            .overlay {
                HStack {
                    Rectangle()
                        .fill(.thinMaterial)
                        .mask(
                            LinearGradient(
                                stops: [
                                    .init(color: .black, location: 0),
                                    .init(color: .black.opacity(0.8), location: 0.55),
                                    .init(color: .clear, location: 1)
                                ],
                                startPoint: .leading,
                                endPoint: .center
                            )
                        )
                    Spacer()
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
                }
            }
            .task(id: TaskID(width: Int(proxy.size.width), isDark: colorScheme == .dark)) {
                await load(width: proxy.size.width)
            }
        }
        .frame(height: height)
        .padding(0)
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

struct GridShape: Shape {
    var spacing: CGFloat = 20

    func path(in rect: CGRect) -> Path {
        var path = Path()
        // Сдвиг, чтобы сетка была симметрична по краям, а не обрезалась с одной стороны
        let offsetX = rect.width.truncatingRemainder(dividingBy: spacing) / 2
        let offsetY = rect.height.truncatingRemainder(dividingBy: spacing) / 2

        var x = offsetX
        while x <= rect.width {
            path.move(to: CGPoint(x: x, y: 0))
            path.addLine(to: CGPoint(x: x, y: rect.height))
            x += spacing
        }
        var y = offsetY
        while y <= rect.height {
            path.move(to: CGPoint(x: 0, y: y))
            path.addLine(to: CGPoint(x: rect.width, y: y))
            y += spacing
        }
        return path
    }
}

struct MapGridPlaceholder: View {
    var spacing: CGFloat = 40

    var body: some View {
        Color.mapGridPlaceholder
            .overlay {
                GridShape(spacing: spacing)
                    .stroke(Color.gray, lineWidth: 0.5)
            }
    }
}
