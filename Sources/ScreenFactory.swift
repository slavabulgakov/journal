import CoreData
import UIKit
import SwiftUI
import Combine

final class ScreenFactory {
    let context: NSManagedObjectContext

    init(context: NSManagedObjectContext) {
        self.context = context
    }

    func makeTemplatesView() -> UIViewController {
        withPresenter(make: { presenter in
            let templatesViewModel = TemplatesListViewModel(context: context, showNotes: { templateListItem in
                presenter.show(self.makeNotesView(templateListItemViewModel: templateListItem))
            }, editTemplate: { templateListItem in
                presenter.show(self.makeTemplateView(templateViewModel: TemplateViewModel(context: self.context, entity: templateListItem?.entity, back: presenter.back)))
            })
            return UIHostingController(rootView: ListView(viewModel: templatesViewModel))
        })
    }

    func makeNoteView(noteViewModel: NoteViewModel) -> UIViewController {
        UIHostingController(rootView: NoteView(viewModel: noteViewModel))
    }

    func makeNotesView(templateListItemViewModel: TemplateListItem) -> UIViewController {
        withPresenter(make: { presenter in
            let notesViewModel = NotesListViewModel(context: context, templateListItemViewModel: templateListItemViewModel, show: { noteListItem in
                let noteViewModel = NoteViewModel(context: self.context, entity: noteListItem.entity, templateListItemViewModel: templateListItemViewModel, editing: false)
                presenter.show(self.makeNoteView(noteViewModel: noteViewModel))
            }, onAdd: {
                let noteViewModel = NoteViewModel(context: self.context, entity: nil, templateListItemViewModel: templateListItemViewModel, editing: true)
                presenter.show(self.makeNoteView(noteViewModel: noteViewModel))
            })
            return UIHostingController(rootView: ListView(viewModel: notesViewModel))
        })
    }

    func makeTemplateView(templateViewModel: TemplateViewModel) -> UIViewController {
        UIHostingController(rootView: TemplateView(viewModel: templateViewModel))
    }

    func makeFieldsView() -> UIViewController {
        withPresenter { presenter in
            let viewModel = CustomFieldsListViewModel(context: context, show: { entity in
                presenter.show(self.makeEditCustomFieldView(customFieldEntity: entity))
            }, present: {
                presenter.show(self.makeEditCustomFieldView(customFieldEntity: nil))
            })
            return UIHostingController(rootView: ListView(viewModel: viewModel))
        }
    }

    func makeEditCustomFieldView(customFieldEntity: CustomFieldEntity?) -> UIViewController {
        withPresenter { presenter in
            let viewModel = CustomFieldViewModel(context: context, entity: customFieldEntity, selectScheme: {
                presenter.presentPicker(make: self.makeSchemesView)
            }, editScheme: { schemeViewModel in
                let nc = UINavigationController(rootViewController: self.makeSchemeView(viewModel: schemeViewModel, back: presenter.dismiss))
                presenter.present(nc)
            })
            return UIHostingController(rootView: CustomFieldView(viewModel: viewModel))
        }
    }

    func makeSchemesView(selectScheme: @escaping (SchemeListItem) -> Void) -> UIViewController {
        withPresenter { presenter in
            let viewModel = SchemesListViewModel(context: context, selectScheme: selectScheme, editScheme: { item in
                let nc = UINavigationController(rootViewController: self.makeSchemeView(viewModel: item, back: presenter.dismiss))
                presenter.present(nc)
            })
            return UIHostingController(rootView: ListView(viewModel: viewModel))
        }
    }

    func makeSchemeView(viewModel: SchemeListItem?, back: @escaping () -> Void) -> UIViewController {
        let schemeViewModel = SchemeViewModel(context: context, entity: viewModel?.entity, back: back)
        return UIHostingController(rootView: SchemeView(viewModel: schemeViewModel))
    }

    func makeMainView() -> UIViewController {
        withPresenter(make: { presenter in
            let mainViewModel = MainListViewModel()
            let items: [(title: String, show: () -> Void)] = [
                ("Templates", { presenter.show(self.makeTemplatesView()) }),
                ("Fields", { presenter.show(self.makeFieldsView()) })
            ]
            for (id, item) in items.enumerated() {
                mainViewModel.add(id: id, title: item.title, show: item.show)
            }
            return UIHostingController(rootView: MainListView(viewModel: mainViewModel))
        })
    }
}
