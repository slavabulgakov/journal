import SwiftUI

struct EditFieldMapView: View {
    @ObservedObject var viewModel: EditFieldViewModel
    @FocusState private var focusedCustomFieldDefinitionTextInput: String?
    @State var isMapPresented = false

    var body: some View {
        if case .location(let lat, let lon) = viewModel.kind {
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
            .listRowBackground(LocationView(lat: lat, lon: lon))
            .alert(error: $viewModel.error) {}
            .sheet(isPresented: $isMapPresented) {
                LocationPickerScreen(
                    initial: CLLocationCoordinate2D(latitude: Double(lat.value)!,
                                                    longitude: Double(lon.value)!),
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
    }

    private struct LocationView: View {
        private static let mapSnapshotService = MapSnapshotService()
        let lat: EditFieldViewModel.Kind.InputValueViewModel
        let lon: EditFieldViewModel.Kind.InputValueViewModel

        var body: some View {
            if let latitude = Double(lat.value), let longitude = Double(lon.value) {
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
final class Foo: EditFieldViewModelDelegate {
    func delete(_ viewModel: EditFieldViewModel) {
    }
}
#Preview {
    let mapSnapshotService = MapSnapshotService()
    let context = PersistentContainerProvider.inMemoryPersistentContainer.viewContext
    let viewModels = [
        EditFieldViewModel(
            kind: .location(
                lat: .init(variable: "lat", value: "48.8583701"),
                lon: .init(variable: "lat", value: "2.2944813")
            ),
            title: "test",
            viewContext: context,
            delegate: Foo()
        ),
        EditFieldViewModel(
            kind: .location(
                lat: .init(variable: "lat", value: "48.8583701"),
                lon: .init(variable: "lat", value: "2.2944813")
            ),
            title: "test",
            viewContext: context,
            delegate: Foo()
        )
    ]
    List {
        ForEach(viewModels) { viewModel in
            EditFieldMapView(viewModel: viewModel)
        }
    }

}
#endif
