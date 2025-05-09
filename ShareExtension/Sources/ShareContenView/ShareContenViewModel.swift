import Combine
import Foundation

@MainActor
final class ShareContenViewModel: ObservableObject, EntityListener {
    var entity: Note? { pickedNote }

    let coordinator: ShareContenViewCoordinator
    @Published var pickedNote: Note?
    private var cancellable: AnyCancellable?

    init(coordinator: ShareContenViewCoordinator, entityListenersManager: EntityListenersManager) {
        self.coordinator = coordinator
        cancellable = entityListenersManager.add(listener: self)
    }

    func showNotePicker() {
        coordinator.showNotePicker(onFinish: { [weak self] in
            self?.pickedNote = $0
        })
    }

    func updated(_ entity: Note) {}

    func deleted() {
        NotificationCenter.default.post(name: .displayableEntityHasBeenDeleted, object: nil)
    }

    func cancel() {
        coordinator.cancel()
    }
}
