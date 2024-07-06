import SwiftUI

extension EditFieldView {
    struct InputWrapperView<InputView: View, ViewModel: InputWrapperViewModel>: View {
        @ObservedObject var viewModel: ViewModel
        @ViewBuilder private let makeInputView: (Binding<ViewModel.T>) -> InputView

        init(viewModel: ViewModel, @ViewBuilder makeInputView: @escaping (Binding<ViewModel.T>) -> InputView) {
            self.viewModel = viewModel
            self.makeInputView = makeInputView
        }

        var body: some View {
            makeInputView($viewModel.value)
        }
    }
}
