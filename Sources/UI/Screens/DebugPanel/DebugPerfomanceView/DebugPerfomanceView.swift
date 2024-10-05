import SwiftUI

struct DebugPerfomanceView: View {
    @ObservedObject var viewModel: DebugPerfomanceViewModel

    var body: some View {
        Button("Generate", action: viewModel.generate).disabled(viewModel.isButtonDisabled)
    }
}
