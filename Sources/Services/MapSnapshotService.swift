import MapKit
import UIKit

actor MapSnapshotService {
    private let cache = NSCache<NSString, UIImage>()
    private var inFlight: [String: Task<UIImage, Error>] = [:]

    func snapshot(
        latitude: Double,
        longitude: Double,
        size: CGSize,
        scale: CGFloat,
        isDark: Bool
    ) async throws -> UIImage {
        let key = "\(latitude),\(longitude),\(Int(size.width))x\(Int(size.height)),\(scale),\(isDark)"

        if let cached = cache.object(forKey: key as NSString) {
            return cached
        }
        // Если такой же запрос уже идёт, ждём его, а не создаём второй
        if let task = inFlight[key] {
            return try await task.value
        }

        let task = Task<UIImage, Error> {
            let options = MKMapSnapshotter.Options()
            options.region = MKCoordinateRegion(
                center: CLLocationCoordinate2D(latitude: latitude, longitude: longitude),
                span: MKCoordinateSpan(latitudeDelta: 0.01, longitudeDelta: 0.01)
            )
            options.size = size
            options.traitCollection = UITraitCollection(traitsFrom: [
                UITraitCollection(displayScale: scale),
                UITraitCollection(userInterfaceStyle: isDark ? .dark : .light)
            ])
            options.showsBuildings = true

            let snapshot = try await MKMapSnapshotter(options: options).start()
            return snapshot.image
        }
        inFlight[key] = task

        defer { inFlight[key] = nil }
        let image = try await task.value
        cache.setObject(image, forKey: key as NSString)
        return image
    }
}
