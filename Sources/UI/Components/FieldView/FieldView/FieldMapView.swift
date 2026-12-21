import SwiftUI

struct FieldMapView: View {
    @ObservedObject var viewModel: FieldMapViewModel

    var body: some View {
        VStack(alignment: .trailing) {
            Button(action: viewModel.executeDefaultAction) {
                Text(viewModel.address)
                    .bold()
                    .multilineTextAlignment(.trailing)
                    .foregroundStyle(Color(.label))
                    .font(.footnote)
                    .padding(.trailing)
            }
            Spacer()
            FieldActionsMenu(viewModel: viewModel)
        }
        .frame(height: 110)
        .frame(maxWidth: .infinity, alignment: .trailing)
        .listRowBackground(
            LeftAlignedMapSnapshotView(loadSnapshot: { size, scale, isDark in
                try await viewModel.mapSnapshot(size: size, scale: scale, isDark: isDark)
            })
            .overlay(content: {
                if viewModel.isExecutingDefaultAction {
                    viewModel.backgroundColor
                }
            })
        )
        .disabled(viewModel.isDisabled)
        .alert(error: $viewModel.error) {}
        .task {
            do {
                try await viewModel.loadAddress()
            } catch {

            }
        }
        .sheet(isPresented: $viewModel.isMapPresented) {
            LocationMapScreen(
                latitude: viewModel.displayedCoordinates!.lat,
                longitude: viewModel.displayedCoordinates!.lon,
                title: viewModel.address
            )
            .presentationDetents([.medium, .large])
        }
    }
}

#if DEBUG
#Preview {
    let mapSnapshotService = MapSnapshotService()
    let context =  PersistentContainerProvider.inMemoryPersistentContainer.viewContext
    let viewModels: [FieldItem] = [
        .map(FieldMapViewModel(
            id: UUID(),
            title: "foo",
            lat: "48.8583701",
            lon: "2.2944813",
            note: Note(context: context),
            viewContext: context,
            mapSnapshotService: mapSnapshotService)
        ),
        .map(FieldMapViewModel(
            id: UUID(),
            title: "foo",
            lat: "50.2158336",
            lon: "8.6397731",
            note: Note(context: context),
            viewContext: context,
            mapSnapshotService: mapSnapshotService)
        )
    ]
    List {
        ForEach(viewModels) { viewModel in
            switch viewModel {
            case .map(let fieldMapViewModel):
                FieldMapView(viewModel: fieldMapViewModel)
            case .regular(let fieldViewModel):
                FieldView(viewModel: fieldViewModel)
            }
        }
    }
}
#endif
