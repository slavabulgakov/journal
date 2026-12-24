import CoreLocation

struct Location: Hashable, Sendable {
    let lat: Double
    let lon: Double

    var coordinate2D: CLLocationCoordinate2D { .init(latitude: lat, longitude: lon) }
    var stringLat: String { String(format: "%.7f", lat) }
    var stringLon: String { String(format: "%.7f", lon) }

    init(lat: Double, lon: Double) {
        self.lat = lat
        self.lon = lon
    }

    init(lat: String, lon: String) throws(JournalError) {
        self.lat = try Double(lat).unwrap()
        self.lon = try Double(lon).unwrap()
    }
}
