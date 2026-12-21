import CoreData
import SwiftUI

class BaseFieldViewModel: BaseViewModel, Identifiable {
    @Published var actions = [Action]()
    @Published var isExecutingDefaultAction = false
    let id: UUID
    var title: String
    var backgroundColor: Color? { isExecutingDefaultAction ? .accentColor : nil }
    var titleColor: Color { isExecutingDefaultAction ? .white : .secondary }
    var actionsButtonColor: Color { isExecutingDefaultAction ? .white : .secondary }
    var executingActionTitle = ""

    private let note: Note
    private let viewContext: NSManagedObjectContext

    init(id: UUID, title: String, note: Note, viewContext: NSManagedObjectContext) {
        self.id = id
        self.title = title
        self.note = note
        self.viewContext = viewContext
    }

    func loadActions() {
        run { () throws(JournalError) in
            var actions = try makeCustomActions()
            if let action = decoratedDefaultAction() {
                actions.append(action)
            }
            self.actions = actions
        }
    }

    func makeCustomActions() throws(JournalError) -> [Action] { [] }

    func makeCustomActions(
        for customFieldDefinition: ValueFetcher<CustomFieldDefinition?>,
        variableValues: [String: String]
    ) throws(JournalError) -> [Action] {
        try customFieldDefinition.value?.actions.map {
            CustomAction($0, variableValues: variableValues)
        } ?? []
    }

    func makeDefaultAction() -> Action? { nil }

    func execute(_ action: any Action) {
        Task {
            await run { () throws(JournalError) in
                try await action.execute()
                try saveRecentAction(action)
            }
        }
    }

    func executeDefaultAction() {
        if let action = decoratedDefaultAction() {
            execute(action)
        }
    }

    private func decoratedDefaultAction() -> Action? {
        guard let action = makeDefaultAction() else { return nil }
        return DecoratorAction(action: action) { [weak self] in
            self?.prepareForDefaultActionExecution(for: action)
        }
    }

    private func prepareForDefaultActionExecution(for action: Action) {
        UIImpactFeedbackGenerator(style: .soft).impactOccurred()
        executingActionTitle = action.executingTitle
        isExecutingDefaultAction = true
        Task {
            do {
                try await Task.sleep(nanoseconds: NSEC_PER_SEC)
            } catch {}
            isExecutingDefaultAction = false
        }
    }

    private func saveRecentAction(_ action: Action) throws(JournalError) {
        guard let customAction = action as? CustomAction else { return }
        let payload = try customAction.makeURL()
        RecentAction.saveNew(
            into: viewContext,
            title: customAction.title,
            payload: payload,
            note: note,
            noteTitle: note.title
        )
    }
}
