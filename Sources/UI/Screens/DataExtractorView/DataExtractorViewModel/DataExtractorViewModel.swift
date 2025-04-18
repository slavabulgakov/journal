import UIKit
import Combine
import SwiftUI

final class DataExtractorViewModel: BaseViewModel {
    enum Mode {
        case fieldPicker
        case text
        case web
    }
    let data: Data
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
    @Published var mode: Mode = .fieldPicker
    @Published var currentURL: URL? {
        didSet {
            if currentURL != nil {
                mode = .web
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
    var textViewButtonSystemIconName: String { mode != .web ? "safari" : "text.alignleft" }
    private let actionLink: ActionLink
    private let coordinator: BaseModalCoordinator<[String: String]>
    private var cancellables = [AnyCancellable]()

    init(actionLink: ActionLink, coordinator: BaseModalCoordinator<[String: String]>, data: Data) {
        self.actionLink = actionLink
        self.coordinator = coordinator
        self.data = data
        super.init()
        onChangeValues()
    }

    func done() {
        let result: [(String, String)] = variableViewModels.compactMap({ viewModel in
            guard let value = viewModel.selectedValue.value else { return nil }
            return (viewModel.variable, value)
        })
        coordinator.dismissAndReturn(Dictionary(result, uniquingKeysWith: { first, _ in first }))
    }

    func cancel() {
        coordinator.dismiss()
    }

    func toggleVariableButtonVisibility() {
        isVariablesListScrollHidden.toggle()
    }

    private func onChangeValues() {
        let allText = [text, (currentURL?.absoluteString ?? ""), webViewContent].joined(separator: "\n")
        run { () throws(JournalError) in
            try parse(text: allText)
        }
    }

    private func parse(text: String) throws(JournalError) {
        let variableValues = try parseVariableValues(from: text)
        let transformedVariableValues = try transform(variableValues: variableValues)
        refreshVariableViewModels(variableValues: transformedVariableValues)
    }

    private func parseVariableValues(from text: String) throws(JournalError) -> [String: [String]] {
        var result = [String: [String]]()
        let variables = Set(actionLink.regexes.flatMap(\.namedCapturingGroup)).intersection(actionLink.schemes.variables)
        log(log: "\(variables)")
        for regex in actionLink.regexes {
            let variableValues = try values(forVariables: variables, text: text, regex: regex)
            log(log: "\(variableValues)")
            for (variable, values) in variableValues {
                result[variable] = (result[variable] ?? []) + values
            }
        }
        return result
    }

    private func transform(variableValues: [String: [String]]) throws(JournalError) -> [String: [String]] {
        var result = [String: [String]]()
        for (variable, values) in variableValues {
            result[variable] = if let transformations = actionLink.variablesTransformations.first(where: { $0.variable == variable }) {
                try transform(values: values, by: transformations.transformations)
            } else {
                values
            }
        }
        return result
    }

    private func transform(values: [String], by transformations: [ActionLink.Transformation]) throws(JournalError) -> [String] {
        var result = [String]()
        for value in values {
            for transformation in transformations {
                result.append(try transform(value: value, regex: transformation.regex, pattern: transformation.pattern) ?? value)
            }
        }
        return result
    }

    private func transform(value: String, regex: String, pattern: String) throws(JournalError) -> String? {
        let variables = regex.namedCapturingGroup
        let variablesValues = try values(forVariables: variables, text: value, regex: regex)
        let variablesWithOneValue = variablesValues.compactMapValues(\.first)
        guard variables.count == variablesWithOneValue.count else { return nil }
        return pattern.replaceVariablesByValues(variablesWithOneValue)
    }

    private func refreshVariableViewModels(variableValues: [String: [String]]) {
        var result = Set<VariableViewModel>()
        variableViewModels.forEach({ $0.resetValues() })
        for (variable, values) in variableValues {
            let viewModel = variableViewModels.first(where: { $0.variable == variable }) ?? VariableViewModel(variable: variable)
            viewModel.append(values: values)
            result.insert(viewModel)
        }
        variableViewModels.forEach({ $0.resetSelectedValueIfNeeded() })
        variableViewModels = Array(result).sorted(by: { $0.variable.compare($1.variable) == .orderedAscending })
    }
}
