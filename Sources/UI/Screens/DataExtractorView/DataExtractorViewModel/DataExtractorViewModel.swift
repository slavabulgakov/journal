import UIKit
import Combine
import SwiftUI

final class DataExtractorViewModel: BaseViewModel {
    @Published var text = "" {
        didSet {
            onChangeValues()
        }
    }
    @Published var variableViewModels = [VariableViewModel]() {
        didSet {
            cancellables.removeAll()
            for viewModel in variableViewModels {
                viewModel.objectWillChange.sink { [objectWillChange] _ in
                    objectWillChange.send()
                }.store(in: &cancellables)
            }
        }
    }
    @Published var isTextViewShown = true
    @Published var currentURL: URL? {
        didSet {
            if currentURL != nil {
                isTextViewShown = false
            }
            onChangeValues()
        }
    }
    var webViewContent: String = "" {
        didSet {
            onChangeValues()
        }
    }
    @Published var isVariablesListScrollHidden: Bool = true
    let isTextViewEditable: Bool
    var variablesListScrollDisabled: Bool { variableViewModels.count <= 3 }
    var variablesListHeight: CGFloat { min(CGFloat(variableViewModels.count), 3.5) * 44.0 }
    var variablesButtonText: String {
        if variableViewModels.count > 0 {
            return variableViewModels.map({ "\($0.variable):\(String.nonBreakingSpace)\($0.selectedValue.title)" }).joined(separator: ", ")
        } else {
            return "Extracted values will be listed here..."
        }
    }
    var variablesButtonIcon: String {
        isVariablesListScrollHidden ? "chevron.down" : "chevron.up"
    }
    var isVariablesButtonDisabled: Bool { variableViewModels.isEmpty }
    var textViewButtonSystemIconName: String { isTextViewShown ? "safari" : "text.alignleft" }
    private let regexes: [String]
    private let coordinator: DataExtractorViewCoordinator
    private let requiredVariables: [String]
    private var cancellables = [AnyCancellable]()

    init(regexes: [String], requiredVariables: [String], text: String, coordinator: DataExtractorViewCoordinator) {
        self.regexes = regexes
        self.coordinator = coordinator
        self.requiredVariables = requiredVariables
        self.text = text
        isTextViewEditable = text.isEmpty
    }

    @MainActor
    func done() {
        let result: [(String, String)] = variableViewModels.compactMap({ viewModel in
            guard let value = viewModel.selectedValue.value else { return nil }
            return (viewModel.variable, value)
        })
        coordinator.dismissAndReturn(Dictionary(result, uniquingKeysWith: { first, _ in first }))
    }

    @MainActor
    func cancel() {
        coordinator.dismiss()
    }

    func toggleVariableButtonVisibility() {
        isVariablesListScrollHidden.toggle()
    }

    private func onChangeValues() {
        let allText = [text, (currentURL?.absoluteString ?? ""), webViewContent].joined(separator: "\n")
        run {
            try parse(text: allText)
        }
    }

    private func parse(text: String) throws {
        var result = Set<VariableViewModel>()
        variableViewModels.forEach({ $0.resetValues() })
        let variables = Set(regexes.flatMap(\.namedCapturingGroup)).intersection(requiredVariables)
        log(variables, type: .debug)
        for regex in regexes {
            let variableValues = try values(forVariables: variables, text: text, regex: regex)
            log(variableValues, type: .debug)
            for (variable, values) in variableValues {
                let viewModel = variableViewModels.first(where: { $0.variable == variable }) ?? VariableViewModel(variable: variable)
                viewModel.append(values: values)
                result.insert(viewModel)
            }
        }
        variableViewModels.forEach({ $0.resetSelectedValueIfNeeded() })
        variableViewModels = Array(result).sorted(by: { $0.variable.compare($1.variable) == .orderedAscending })
    }
}
