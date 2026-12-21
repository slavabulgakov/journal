import SwiftUI

struct EditFieldMapView: View {
    @ObservedObject var viewModel: EditFieldMapViewModel
    @State var isMapPresented = false

    var body: some View {
        HStack {
            Button(action: viewModel.delete, label: { Image(systemName: "trash") })
                .buttonStyle(.plain)
                .foregroundColor(.red)
            Button {
                isMapPresented = true
            } label: {
                Color.clear
            }
            .accessibilityLabel("Edit location")
        }
        .frame(height: 110)
        .listRowBackground(LocationView(lat: viewModel.lat, lon: viewModel.lon))
        .alert(error: $viewModel.error) {}
        .sheet(isPresented: $isMapPresented) {
            LocationPickerScreen(
                initial: CLLocationCoordinate2D(latitude: Double(viewModel.lat)!,
                                                longitude: Double(viewModel.lon)!),
                loadAddress: { lat, lon in
//                        await viewModel.address(latitude: lat, longitude: lon)
                    "Address"
                },
                onSave: {
                    viewModel.updateLocation($0)
                }
            )
            .presentationDetents([.medium, .large])
        }
    }

    private struct LocationView: View {
        private static let mapSnapshotService = MapSnapshotService()
        let lat: String
        let lon: String

        var body: some View {
            if let latitude = Double(lat), let longitude = Double(lon) {
                MapSnapshotView { size, scale, isDark in
                    try await Self.mapSnapshotService.snapshotCenteredMap(
                        latitude: latitude,
                        longitude: longitude,
                        size: size,
                        scale: scale,
                        isDark: isDark
                    )
                }
                .id("\(latitude),\(longitude)")
            }
        }
    }
}

#if DEBUG
final class MockEditFieldViewModelDelegate: EditFieldViewModelDelegate {
    func deleteField(withID id: UUID) {}
}
#Preview {
    let context = PersistentContainerProvider.inMemoryPersistentContainer.viewContext
    let viewModels = [
        EditFieldMapViewModel(
            title: "test",
            lat: "48.8583701",
            lon: "2.2944813",
            viewContext: context,
            delegate: MockEditFieldViewModelDelegate()
        ),
        EditFieldMapViewModel(
            title: "test",
            lat: "48.8583701",
            lon: "2.2944813",
            viewContext: context,
            delegate: MockEditFieldViewModelDelegate()
        )
    ]
    List {
        ForEach(viewModels) { viewModel in
            EditFieldMapView(viewModel: viewModel)
        }
    }

}
#endif
