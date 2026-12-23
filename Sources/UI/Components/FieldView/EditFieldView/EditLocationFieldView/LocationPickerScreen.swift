import SwiftUI
import MapKit

struct LocationPickerScreen: View {
    typealias AddressLoader = (Location) async throws -> String?

    private let initial: Location
    let loadAddress: AddressLoader
    let onSave: (Location) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var region: MKCoordinateRegion
    @State private var address: String?

    init(initial: Location,
         loadAddress: @escaping AddressLoader,
         onSave: @escaping (Location) -> Void) {
        self.initial = initial
        self.loadAddress = loadAddress
        self.onSave = onSave
        _region = State(initialValue: MKCoordinateRegion(
            center: initial.coordinate2D,
            span: LocationMapLayout.coordinateSpan
        ))
    }

    private var hasChanges: Bool {
        abs(region.center.latitude - initial.lat) > 1e-6 ||
        abs(region.center.longitude - initial.lon) > 1e-6
    }

    var body: some View {
        NavigationStack {
            Map(coordinateRegion: $region)
                .overlay { pin }
                .overlay(alignment: .top) { addressLabel }
                .ignoresSafeArea(edges: .bottom)
                .navigationTitle("Локация")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Отмена") { dismiss() }
                    }
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Готово") {
                            onSave(Location(lat: region.center.latitude, lon: region.center.longitude))
                            dismiss()
                        }
                        .disabled(!hasChanges)
                    }
                }
                // Адрес обновляется, когда карту перестали двигать
                .task(id: Location(
                    lat: (region.center.latitude * 1e5).rounded() / 1e5,
                    lon: (region.center.longitude * 1e5).rounded() / 1e5
                )) {
                    do {
                        try await Task.sleep(nanoseconds: 600_000_000)
                        address = try await loadAddress(Location(
                            lat: region.center.latitude,
                            lon: region.center.longitude
                        ))
                    } catch {
                    }
                }
        }
        .interactiveDismissDisabled(hasChanges)
    }

    /// Остриё булавки должно приходиться ровно на центр карты
    private var pin: some View {
        ZStack {
            Circle()
                .fill(.black.opacity(0.35))
                .frame(width: 6, height: 6)
            Image(systemName: "mappin")
                .font(.system(size: 34, weight: .semibold))
                .foregroundStyle(.red)
                .offset(y: -17)
        }
        .allowsHitTesting(false)
    }

    @ViewBuilder
    private var addressLabel: some View {
        if let address {
            Text(address)
                .font(.footnote.weight(.medium))
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(.ultraThinMaterial, in: Capsule())
                .padding(.top, 8)
                .allowsHitTesting(false)
        }
    }
}
