import CoreData
import UIKit
import SwiftUI
import Combine

final class ScreenFactory {
    let context: NSManagedObjectContext
    var show: ((UIViewController) -> Void) = { _ in assertionFailure("there is no `show` closure") }
    var back: (() -> Void) = { assertionFailure("there is no `back` closure") }

    init(context: NSManagedObjectContext) {
        self.context = context
    }

    func makeTemplatesView() -> UIViewController {
        let templatesViewModel = TemplatesListViewModel(context: context, showNotes: { templateListItemViewModel in
            self.show(self.makeNotesView(templateListItemViewModel: templateListItemViewModel))
        }, addTemplate: {
            self.show(self.makeTemplateView(templateViewModel: TemplateViewModel(context: self.context, entity: nil)))
        })
        return UIHostingController(rootView: ListView(viewModel: templatesViewModel))
    }

    func makeNoteView(noteViewModel: NoteViewModel) -> UIViewController {
        UIHostingController(rootView: NoteView(viewModel: noteViewModel))
    }

    func makeNotesView(templateListItemViewModel: TemplateListItemViewModel) -> UIViewController {
        let notesViewModel = NotesListViewModel(context: context, templateListItemViewModel: templateListItemViewModel, show: { noteListItem in
            let noteViewModel = NoteViewModel(context: self.context, entity: noteListItem.entity, templateListItemViewModel: templateListItemViewModel, editing: false)
            self.show(self.makeNoteView(noteViewModel: noteViewModel))
        }, onAdd: {
            let noteViewModel = NoteViewModel(context: self.context, entity: nil, templateListItemViewModel: templateListItemViewModel, editing: true)
            self.show(self.makeNoteView(noteViewModel: noteViewModel))
        })
        return UIHostingController(rootView: ListView(viewModel: notesViewModel))
    }

    func makeTemplateView(templateViewModel: TemplateViewModel) -> UIViewController {
        UIHostingController(rootView: TemplateView(viewModel: templateViewModel))
    }

    func makeFieldsView() -> UIViewController {
        let viewModel = CustomFieldsListViewModel(context: context, show: { entity in
            self.show(self.makeEditCustomFieldView(customFieldEntity: entity))
        })
        return UIHostingController(rootView: ListView(viewModel: viewModel))
    }

    func makeEditCustomFieldView(customFieldEntity: CustomFieldEntity?) -> UIViewController {
        let viewModel = CustomFieldViewModel(context: context, entity: customFieldEntity, selectScheme: {
            self.showPicker(self.makeSchemesView)
        }, onSave: back, editScheme: { schemeViewModel in
            self.show(self.makeSchemeView(viewModel: schemeViewModel))
        })
        return UIHostingController(rootView: EditCustomFieldView(viewModel: viewModel))
    }

    func makeSchemesView(selectScheme: @escaping (SchemeListItem) -> Void) -> UIViewController {
        let viewModel = SchemesListViewModel(context: context, selectScheme: selectScheme, addScheme: {
            self.show(self.makeSchemeView(viewModel: nil))
        })
        return UIHostingController(rootView: ListView(viewModel: viewModel))
    }

    func makeSchemeView(viewModel: SchemeListItem?) -> UIViewController {
        let schemeViewModel = SchemeViewModel(context: context, entity: viewModel?.entity)
        return UIHostingController(rootView: SchemeView(viewModel: schemeViewModel))
    }

    func makeMainView() -> UIViewController {
        let mainViewModel = MainListViewModel()
        let items: [(title: String, show: () -> Void)] = [
            ("Templates", { self.show(self.makeTemplatesView()) }),
            ("Fields", { self.show(self.makeFieldsView()) })
        ]
        for (id, item) in items.enumerated() {
            mainViewModel.add(id: id, title: item.title, show: item.show)
        }
        return UIHostingController(rootView: ListView(viewModel: mainViewModel))
    }

    private func showPicker<T>(_ make: (@escaping (T) -> Void) -> UIViewController) -> AnyPublisher<T, Never> {
        let publisher = PassthroughSubject<T, Never>()
        let vc = make { pickedValue in
            publisher.send(pickedValue)
            self.back()
        }
        show(vc)
        return publisher.eraseToAnyPublisher()
    }
}
