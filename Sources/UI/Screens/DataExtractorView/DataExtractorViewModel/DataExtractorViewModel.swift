import UIKit
import Combine
import SwiftUI

final class DataExtractorViewModel: BaseViewModel {
    // "value1-89991327913-value3 value11-89196054120-value31 https://maps.app.goo.gl/UXodM5Tf2PMCVNJr8?g_st=com.google.maps.preview.copy https://ru.wikipedia.org/wiki"
    @Published var fullText = "" {
        didSet {
            onChangeValues()
        }
    }
    @Published var foundFields = [FoundField]()
    @Published var isTextViewShown = true
    @Published var currentURL: URL? {
        didSet {
            if currentURL != nil {
                isTextViewShown = false
            }
            onChangeValues()
        }
    }
    var foundFieldsListScrollDisabled: Bool { foundFields.count <= 3 }
    var foundFieldsListHeight: CGFloat { min(CGFloat(foundFields.count), 3.5) * 44.0 }
    private let regexes: [String]
    private let coordinator: DataExtractorViewCoordinator

    init(regexes: [String], coordinator: DataExtractorViewCoordinator) {
        self.regexes = regexes
        self.coordinator = coordinator
    }

    @MainActor
    func done() {
        let result: [(String, String)] = foundFields.compactMap({ field in
            guard let value = field.selectedValue.value else { return nil }
            return (field.name, value)
        })
        coordinator.dismissAndReturn(Dictionary(uniqueKeysWithValues: result))
    }

    @MainActor
    func cancel() {
        coordinator.dismiss()
    }

    private func onChangeValues() {
        let allText = [fullText, (currentURL?.absoluteString ?? "")].joined(separator: "\n")
        run {
            try parse(text: allText)
        }
    }

    private func parse(text: String) throws {
        var result = Set<FoundField>()
        foundFields.forEach({ $0.resetFoundValues() })
        for regex in regexes {
            let namedGroups = namedGroups(ofRegex: regex)
            log(namedGroups, type: .debug)
            let fields = try values(forNamedGroups: namedGroups, text: text, regex: regex)
            print(fields)
            for (name, values) in fields {
                let field = foundFields.first(where: { $0.name == name }) ?? FoundField(name: name)
                field.append(values: values)
                result.insert(field)
            }
        }
        foundFields.forEach({ $0.resetSelectedValueIfNeeded() })
        foundFields = Array(result).sorted(by: { $0.name.compare($1.name) == .orderedAscending })
    }
}
