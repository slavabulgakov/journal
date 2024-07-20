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
    private let actionLink: ActionLink
    private let coordinator: BaseModalCoordinator<[String: String]>
    private let extensionContext: () -> NSExtensionContext?
    private var cancellables = [AnyCancellable]()

    init(actionLink: ActionLink, coordinator: BaseModalCoordinator<[String: String]>, extensionContext: @escaping () -> NSExtensionContext?) {
        self.actionLink = actionLink
        self.coordinator = coordinator
        self.extensionContext = extensionContext
    }

    @MainActor
    func loadData() {
        guard let extensionItems = extensionContext()?.inputItems as? [NSExtensionItem] else {
            log(log: "ExtensionContext should be available", type: .error)
            return
        }

        let providers = extensionItems.flatMap({ $0.attachments ?? [] })
        Task {
            let url = try await providers.first?.loadItem(forTypeIdentifier: "public.url") as? URL
            text = url?.absoluteString ?? ""
        }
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
        let variableValues = try parseVariableValues(from: text)
        let transformedVariableValues = try transform(variableValues: variableValues)
        refreshVariableViewModels(variableValues: transformedVariableValues)
    }

    private func parseVariableValues(from text: String) throws -> [String: [String]] {
        var result = [String: [String]]()
        let variables = Set(actionLink.regexes.flatMap(\.namedCapturingGroup)).intersection(actionLink.schemes.variables)
        log(variables)
        for regex in actionLink.regexes {
            let variableValues = try values(forVariables: variables, text: text, regex: regex)
            log(variableValues)
            for (variable, values) in variableValues {
                result[variable] = (result[variable] ?? []) + values
            }
        }
        return result
    }

    private func transform(variableValues: [String: [String]]) throws -> [String: [String]] {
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

    private func transform(values: [String], by transformations: [ActionLink.Transformation]) throws -> [String] {
        var result = [String]()
        for value in values {
            for transformation in transformations {
                result.append(try transform(value: value, regex: transformation.regex, pattern: transformation.pattern) ?? value)
            }
        }
        return result
    }

    private func transform(value: String, regex: String, pattern: String) throws -> String? {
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

private enum UTIKey: String, CaseIterable {
    case text = "public.text"
    case url = "public.url"
    case image = "public.image"
    case movie = "public.movie"
}
