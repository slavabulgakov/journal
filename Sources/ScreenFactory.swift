import CoreData
import UIKit
import SwiftUI
import Combine

final class ScreenFactory {
    let context: NSManagedObjectContext

    init(context: NSManagedObjectContext) {
        self.context = context
    }

    func makeTemplatesListView() -> UIViewController {
        withPresenter(make: { presenter in
            let templatesListViewModel = TemplatesListViewModel(context: context, showNotes: { templateListItem in
                presenter.show(self.makeNotesView(templateListItem))
            }, editTemplate: { templateListItem in
                presenter.show(self.makeTemplateView(templateListItem))
            })
            return UIHostingController(rootView: ListView(viewModel: templatesListViewModel))
        })
    }

    func makeNoteView(_ templateListItem: TemplateListItem, noteListItem: NoteListItem?, editing: Bool) -> UIViewController {
        withPresenter { presenter in
            let noteViewModel = NoteViewModel(
                context: context,
                entity: noteListItem?.entity,
                templateListItem: templateListItem,
                editing: editing,
                addCustomField: {
                    presenter.presentPicker { selectItem in
                        self.makeCustomFieldView(nil, selectItem: selectItem)
                    }
                }
            )
            return UIHostingController(rootView: NoteView(viewModel: noteViewModel))
        }
    }

    func makeNotesView(_ templateListItem: TemplateListItem) -> UIViewController {
        withPresenter(make: { presenter in
            let notesViewModel = NotesListViewModel(
                context: context,
                templateListItem: templateListItem,
                show: { noteListItem in
                    presenter.show(self.makeNoteView(templateListItem, noteListItem: noteListItem, editing: noteListItem == nil))
                }
            )
            return UIHostingController(rootView: ListView(viewModel: notesViewModel))
        })
    }

    func makeTemplateView(_ templateListItem: TemplateListItem?) -> UIViewController {
        withPresenter { presenter in
            let templateViewModel = TemplateViewModel(
                context: context,
                entity: templateListItem?.entity,
                back: presenter.back,
                addCustomField: {
                    presenter.presentPicker { selectItem in
                        self.makeCustomFieldView(nil, selectItem: selectItem)
                    }
                }
            )
            return UIHostingController(rootView: TemplateView(viewModel: templateViewModel))
        }
    }

    func makeFieldsView() -> UIViewController {
        withPresenter { presenter in
            let viewModel = CustomFieldsListViewModel(context: context, show: { entity in
                presenter.presentPicker(make: { selectItem in
                    self.makeCustomFieldView(entity, selectItem: selectItem)
                })
            })
            return UIHostingController(rootView: ListView(viewModel: viewModel))
        }
    }

    func makeCustomFieldView(_ item: CustomFieldsListItem?, selectItem: @escaping (CustomFieldsListItem) -> Void) -> UIViewController {
        withPresenter { presenter in
            let viewModel = CustomFieldViewModel(context: context, item: item, selectScheme: {
                presenter.presentPicker(make: self.makeSchemesView)
            }, editScheme: { schemeViewModel in
                let schemeView = self.makeSchemeView(schemeViewModel, back: presenter.dismiss)
                let nc = UINavigationController(rootViewController: schemeView)
                presenter.present(nc)
            }, back: presenter.dismiss, selectItem: selectItem)
            let customFieldView = CustomFieldView(viewModel: viewModel)
            return UIHostingController(rootView: customFieldView)
        }
    }

    func makeSchemesView(selectScheme: @escaping (SchemeListItem) -> Void) -> UIViewController {
        withPresenter { presenter in
            let viewModel = SchemesListViewModel(context: context, selectScheme: selectScheme, editScheme: { item in
                let nc = UINavigationController(rootViewController: self.makeSchemeView(item, back: presenter.dismiss))
                presenter.present(nc)
            })
            return UIHostingController(rootView: ListView(viewModel: viewModel))
        }
    }

    func makeSchemeView(_ schemeListItem: SchemeListItem?, back: @escaping () -> Void) -> UIViewController {
        let schemeViewModel = SchemeViewModel(context: context, entity: schemeListItem?.entity, back: back)
        return UIHostingController(rootView: SchemeView(viewModel: schemeViewModel))
    }

    func makeMainView() -> UIViewController {
        withPresenter(make: { presenter in
            let mainViewModel = MainListViewModel()
            let items: [(title: String, show: () -> Void)] = [
                ("Templates", { presenter.show(self.makeTemplatesListView()) }),
                ("Fields", { presenter.show(self.makeFieldsView()) })
            ]
            for (id, item) in items.enumerated() {
                mainViewModel.add(id: id, title: item.title, show: item.show)
            }
            return UIHostingController(rootView: MainListView(viewModel: mainViewModel))
        })
    }
}
