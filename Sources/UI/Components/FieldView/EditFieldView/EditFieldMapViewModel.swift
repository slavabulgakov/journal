import CoreData
import SwiftUI

final class EditFieldMapViewModel: BaseViewModel, Identifiable {
    let viewContext: NSManagedObjectContext
    @Published var lat: String
    @Published var lon: String
    @Published var title: String
    let id: UUID
    private weak var delegate: EditFieldViewModelDelegate?

    init(
        id: UUID,
        title: String,
        lat: String,
        lon: String,
        viewContext: NSManagedObjectContext,
        delegate: EditFieldViewModelDelegate
    ) {
        self.id = id
        self.title = title
        self.lat = lat
        self.lon = lon
        self.delegate = delegate
        self.viewContext = viewContext
        super.init()
    }

    init(
        title: String,
        lat: String,
        lon: String,
        viewContext: NSManagedObjectContext,
        delegate: EditFieldViewModelDelegate
    ) {
        id = UUID()
        self.title = title
        self.lat = lat
        self.lon = lon
        self.viewContext = viewContext
        self.delegate = delegate
        super.init()
    }

    func delete() {
        delegate?.deleteField(withID: id)
    }

    var isEmpty: Bool {
        lat.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            && lon.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    func updateLocation(_ location: CLLocationCoordinate2D) {
        lat = "\(location.latitude)"
        lon = "\(location.longitude)"
    }
}
