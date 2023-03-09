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
        let templatesViewModel = TemplatesListViewModel(context: context, show: { templateListItemViewModel in
            self.show(self.makeNotesView(templateListItemViewModel: templateListItemViewModel))
        }, showTemplate: { templateViewModel in
            self.show(self.makeTemplateView(templateViewModel: templateViewModel))
        })
        return UIHostingController(rootView: ListView(viewModel: templatesViewModel))
    }

    func makeNoteView(noteViewModel: NoteViewModel) -> UIViewController {
        UIHostingController(rootView: NoteView(viewModel: noteViewModel))
    }

    func makeNotesView(templateListItemViewModel: TemplateListItemViewModel) -> UIViewController {
        let notesViewModel = NotesListViewModel(context: context, templateListItemViewModel: templateListItemViewModel, show: { noteViewModel in
            self.show(self.makeNoteView(noteViewModel: noteViewModel))
        })
        return UIHostingController(rootView: ListView(viewModel: notesViewModel))
    }

    func makeTemplateView(templateViewModel: TemplateViewModel) -> UIViewController {
        UIHostingController(rootView: TemplateView(viewModel: templateViewModel))
    }

    func makeFieldsView() -> UIViewController {
        let viewModel = CustomFieldsListViewModel(context: context, show: { customFieldsListItem in
            self.show(self.makeEditCustomFieldView(customFieldEntity: customFieldsListItem.entity))
        })
        return UIHostingController(rootView: ListView(viewModel: viewModel))
    }

    func makeEditCustomFieldView(customFieldEntity: CustomFieldEntity) -> UIViewController {
        let viewModel = CustomFieldViewModel(context: context, entity: customFieldEntity, selectScheme: {
            self.showPicker(self.makeSchemesView)
        }, onSave: back, editScheme: { schemeViewModel in
            self.show(self.makeSchemeView(viewModel: schemeViewModel))
        })
        return UIHostingController(rootView: EditCustomFieldView(viewModel: viewModel))
    }

    func makeSchemesView(selectScheme: @escaping (SchemeViewModel) -> Void) -> UIViewController {
        let viewModel = SchemesListViewModel(context: context, editScheme: { viewModel in
            self.show(self.makeSchemeView(viewModel: viewModel))
        }, selectScheme: selectScheme)
        return UIHostingController(rootView: ListView(viewModel: viewModel))
    }

    func makeSchemeView(viewModel: SchemeViewModel) -> UIViewController {
        UIHostingController(rootView: SchemeView(viewModel: viewModel))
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
