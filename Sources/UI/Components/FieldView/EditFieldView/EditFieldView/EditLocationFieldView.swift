import SwiftUI

struct EditLocationFieldView: View {
    @ObservedObject var viewModel: EditLocationFieldViewModel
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
        .listRowBackground(LocationView(viewModel: viewModel))
        .alert(error: $viewModel.error) {}
        .sheet(isPresented: $isMapPresented) {
            LocationPickerScreen(
                initial: CLLocationCoordinate2D(latitude: Double(viewModel.lat)!,
                                                longitude: Double(viewModel.lon)!),
                loadAddress: { lat, lon in
                    try await viewModel.loadAddress(lat: lat, lon: lon)
                },
                onSave: {
                    viewModel.updateLocation($0)
                }
            )
            .presentationDetents([.medium, .large])
        }
    }

    private struct LocationView: View {
        @ObservedObject var viewModel: EditLocationFieldViewModel

        var body: some View {
            if let latitude = Double(viewModel.lat), let longitude = Double(viewModel.lon) {
                MapSnapshotView { size, scale, isDark in
                    try await viewModel.mapSnapshot(size: size, scale: scale, isDark: isDark)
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
    let mapSnapshotService = MapSnapshotService()
    let viewModels = [
        EditLocationFieldViewModel(
            title: "test",
            lat: "48.8583701",
            lon: "2.2944813",
            viewContext: context,
            mapSnapshotService: mapSnapshotService,
            delegate: MockEditFieldViewModelDelegate()
        ),
        EditLocationFieldViewModel(
            title: "test",
            lat: "48.8583701",
            lon: "2.2944813",
            viewContext: context,
            mapSnapshotService: mapSnapshotService,
            delegate: MockEditFieldViewModelDelegate()
        )
    ]
    List {
        ForEach(viewModels) { viewModel in
            EditLocationFieldView(viewModel: viewModel)
        }
    }

}
#endif
