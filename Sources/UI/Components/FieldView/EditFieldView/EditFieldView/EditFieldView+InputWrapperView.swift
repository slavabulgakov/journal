import SwiftUI

extension EditFieldView {
    struct InputWrapperView<InputView: View, ViewModel: InputWrapperViewModel>: View {
        @ObservedObject var viewModel: ViewModel
        @ViewBuilder private let makeInputView: (Binding<ViewModel.T>) -> InputView

        /*
         тут могут быть проблемы описанные в статье https://rensbr.eu/blog/swiftui-escaping-closures/.
         пока их не замечал. надо подумать над тем нужно ли получать makeInputView как
         @escaping. я пробовал не использовать @escaping и превращать makeInputView во
         вьюшку в конструкторе, но наткнулся на то, что при передаче значений от
         DataExtractor TextInput не показывает обновленные значения.
        */
        init(viewModel: ViewModel, @ViewBuilder makeInputView: @escaping (Binding<ViewModel.T>) -> InputView) {
            self.viewModel = viewModel
            self.makeInputView = makeInputView
        }

        var body: some View {
            makeInputView($viewModel.value)
        }
    }
}
