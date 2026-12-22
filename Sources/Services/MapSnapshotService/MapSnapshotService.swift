import MapKit
import UIKit

actor MapSnapshotService {
    private let imageCache = NSCache<NSString, UIImage>()
    private var imageTasks: [String: Task<UIImage, Error>] = [:]
    
    private let addressCache = NSCache<NSString, NSString>()
    private var addressTasks: [String: Task<String?, Error>] = [:]

    private enum MapAlignment {
        case centered
        case left
    }

    func snapshot(
        latitude: Double,
        longitude: Double,
        size: CGSize,
        scale: CGFloat,
        isDark: Bool
    ) async throws -> UIImage {
        try await snapshot(
            latitude: latitude, longitude: longitude, size: size, scale: scale, isDark: isDark, alignment: .centered
        )
    }

    func leftAlignedMapSnapshot(
        latitude: Double,
        longitude: Double,
        size: CGSize,
        scale: CGFloat,
        isDark: Bool
    ) async throws -> UIImage {
        try await snapshot(
            latitude: latitude, longitude: longitude, size: size, scale: scale, isDark: isDark, alignment: .left
        )
    }

    private func snapshot(
        latitude: Double,
        longitude: Double,
        size: CGSize,
        scale: CGFloat,
        isDark: Bool,
        alignment: MapAlignment
    ) async throws -> UIImage {
        let key = "\(latitude),\(longitude),\(Int(size.width))x\(Int(size.height)),\(scale),\(isDark),\(alignment)"

        if let cached = imageCache.object(forKey: key as NSString) { return cached }
        if let task = imageTasks[key] { return try await task.value }

        let task = Task<UIImage, Error> {
            let options = MKMapSnapshotter.Options()
            let coordinate = CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
            switch alignment {
            case .centered:
                options.region = MKCoordinateRegion(center: coordinate, span: LocationMapLayout.coordinateSpan)
            case .left:
                let pin = MKMapPoint(coordinate)
                let heightMP = MKMapPointsPerMeterAtLatitude(latitude) * LocationMapLayout.visibleHeightMeters
                let widthMP = heightMP * Double(size.width / size.height)
                options.mapRect = MKMapRect(
                    x: pin.x - widthMP * Double(LocationMapLayout.leftAlignedMapPinX),
                    y: pin.y - heightMP * 0.5,
                    width: widthMP,
                    height: heightMP
                )
                options.pointOfInterestFilter = .excludingAll
            }
            options.size = size
            options.traitCollection = UITraitCollection(traitsFrom: [
                UITraitCollection(displayScale: scale),
                UITraitCollection(userInterfaceStyle: isDark ? .dark : .light)
            ])
            options.showsBuildings = true
            return try await MKMapSnapshotter(options: options).start().image
        }
        imageTasks[key] = task
        defer { imageTasks[key] = nil }

        let image = try await task.value
        imageCache.setObject(image, forKey: key as NSString)
        return image
    }

    func address(latitude: Double, longitude: Double) async throws -> String? {
        // Округляем, чтобы близкие точки не плодили разные запросы
        let key = String(format: "%.5f,%.5f", latitude, longitude)

        if let cached = addressCache.object(forKey: key as NSString) { return cached as String }
        if let task = addressTasks[key] { return try await task.value }

        let task = Task<String?, Error> {
            // CLGeocoder обрабатывает один запрос за раз, поэтому на каждый запрос свой экземпляр
            let geocoder = CLGeocoder()
            let location = CLLocation(latitude: latitude, longitude: longitude)
            let placemarks = try await geocoder.reverseGeocodeLocation(location)
            return placemarks.first.flatMap(MapSnapshotService.format)
        }
        addressTasks[key] = task
        defer { addressTasks[key] = nil }

        let result = try await task.value
        if let result { addressCache.setObject(result as NSString, forKey: key as NSString) }
        return result
    }

    private static func format(_ placemark: CLPlacemark) -> String? {
        let street = [placemark.thoroughfare, placemark.subThoroughfare]
            .compactMap { $0 }
            .joined(separator: " ")

        var parts: [String] = []
        // name часто дублирует улицу или совпадает с городом, такие значения пропускаем
        if let name = placemark.name, name != street, name != placemark.locality {
            parts.append(name)
        }
        if !street.isEmpty { parts.append(street) }
        if let city = placemark.locality { parts.append(city) }

        return parts.isEmpty ? placemark.country : parts.joined(separator: "\n")
    }
}
