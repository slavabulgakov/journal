import MapKit

enum LocationMapLayout {
    /// Положение точки по горизонтали: 0 = левый край, 0.5 = центр.
    static let leftAlignedMapPinX: CGFloat = 0.25

    /// Zoom for left aligned map.
    /// Сколько метров карты видно по вертикали.
    static let visibleHeightMeters: Double = 150

    /// Zoom for center aligned map.
    static let coordinateSpan = {
        let span = 0.0015
        return MKCoordinateSpan(latitudeDelta: span, longitudeDelta: span)
    }()
}
