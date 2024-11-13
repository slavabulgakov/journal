import SwiftUI

struct DebugPerfomanceView: View {
    @ObservedObject var viewModel: DebugPerfomanceViewModel

    var body: some View {
        VStack {
            TextInput("max count", text: $viewModel.max)
            Button("Generate", action: viewModel.generate).disabled(viewModel.isButtonDisabled)
        }.padding()
    }
}
