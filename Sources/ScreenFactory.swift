import CoreData
import UIKit
import SwiftUI
import Combine

final class ScreenFactory {
    private let coreData: CoreData
    private var context: NSManagedObjectContext { coreData.viewContext }

    init(coreData: CoreData) {
        self.coreData = coreData
    }

    func makeTemplatesListView() -> UIViewController {
        withPresenter(make: { presenter in
            let templatesListViewModel = TemplatesListViewModel(context: context, showNotes: { templateListItem in
                presenter.show(self.makeNotesView(templateListItem))
            }, editTemplate: { templateListItem in
                presenter.show(self.makeTemplateView(templateListItem))
            })
            return UIHostingController(rootView: ListView(viewModel: templatesListViewModel), title: templatesListViewModel.title)
        })
    }

    func makeNoteView(_ templateListItem: TemplateListItem, noteListItem: NoteListItem?, editing: Bool) -> UIViewController {
        withPresenter { presenter in
            let noteViewModel = NoteViewModel(
                coreData: coreData,
                entity: noteListItem?.entity,
                templateListItem: templateListItem,
                editing: editing,
                addCustomField: {
                    presenter.presentPicker { selectItem in
                        self.makeCustomFieldView(nil, selectItem: selectItem)
                    }
                }
            )
            return UIHostingController(rootView: NoteView(viewModel: noteViewModel), title: noteViewModel.title)
        }
    }

    func makeNotesView(_ templateListItem: TemplateListItem) -> UIViewController {
        withPresenter(make: { presenter in
            let notesViewModel = NotesListViewModel(
                coreData: coreData,
                entity: templateListItem.entity,
                show: { noteListItem in
                    presenter.show(self.makeNoteView(templateListItem, noteListItem: noteListItem, editing: noteListItem == nil))
                },
                back: presenter.back
            )
            return UIHostingController(rootView: ListView(viewModel: notesViewModel), title: notesViewModel.title)
        })
    }

    func makeTemplateView(_ templateListItem: TemplateListItem?) -> UIViewController {
        withPresenter { presenter in
            let templateViewModel = TemplateViewModel(
                coreData: coreData,
                entity: templateListItem?.entity,
                back: presenter.back,
                addCustomField: {
                    presenter.presentPicker { selectItem in
                        self.makeCustomFieldView(nil, selectItem: selectItem)
                    }
                }
            )
            return UIHostingController(rootView: TemplateView(viewModel: templateViewModel), title: templateViewModel.title)
        }
    }

    func makeFieldsView() -> UIViewController {
        withPresenter { presenter in
            let viewModel = CustomFieldsListViewModel(context: context, show: { entity in
                presenter.presentPicker(make: { selectItem in
                    self.makeCustomFieldView(entity, selectItem: selectItem)
                })
            })
            return UIHostingController(rootView: ListView(viewModel: viewModel), title: viewModel.title)
        }
    }

    func makeCustomFieldView(_ item: CustomFieldsListItem?, selectItem: @escaping (CustomFieldsListItem) -> Void) -> UIViewController {
        withPresenter { presenter in
            let viewModel = CustomFieldViewModel(coreData: coreData, item: item, selectScheme: {
                presenter.presentPicker(make: self.makeSchemesListView)
            }, editScheme: { schemeListItem in
                presenter.presentPicker(make: { back in
                    self.makeSchemeView(schemeListItem, back: { back(()) })
                })
            }, back: presenter.dismiss, selectItem: selectItem)
            let customFieldView = CustomFieldView(viewModel: viewModel)
            return UIHostingController(rootView: customFieldView, title: viewModel.title)
        }
    }

    func makeSchemesListView(selectScheme: ((SchemeListItem) -> Void)?) -> UIViewController {
        withPresenter { presenter in
            let viewModel = SchemesListViewModel(coreData: coreData, isEditShown: selectScheme != nil, action: { action in
                let item: SchemeListItem?
                switch (action, selectScheme) {
                case (.select(let schemeListItem), let selectScheme?):
                    selectScheme(schemeListItem)
                    return Empty(completeImmediately: true).eraseToAnyPublisher()
                case (.edit(let schemeListItem), _?), (.select(let schemeListItem), nil):
                    item = schemeListItem
                case (.add, _):
                    item = nil
                case (.edit, nil):
                    assertionFailure("selectScheme should be nil")
                    item = nil
                }
                return presenter.presentPicker { back in
                    self.makeSchemeView(item, back: { back(()) })
                }
            })
            return UIHostingController(rootView: ListView(viewModel: viewModel), title: viewModel.title)
        }
    }

    func makeSchemeView(_ schemeListItem: SchemeListItem?, back: @escaping () -> Void) -> UIViewController {
        let schemeViewModel = SchemeViewModel(coreData: coreData, entity: schemeListItem?.entity, back: back)
        return UIHostingController(rootView: SchemeView(viewModel: schemeViewModel), title: schemeViewModel.title)
    }

    func makeMainView() -> UIViewController {
        withPresenter(make: { presenter in
            let mainViewModel = MainListViewModel()
            let items: [(title: String, show: () -> Void)] = [
                ("Templates", { presenter.show(self.makeTemplatesListView()) }),
                ("Fields", { presenter.show(self.makeFieldsView()) }),
                ("Schemes", { presenter.show(self.makeSchemesListView(selectScheme: nil)) })
            ]
            for (id, item) in items.enumerated() {
                mainViewModel.add(id: id, title: item.title, show: item.show)
            }
            return UIHostingController(rootView: MainListView(viewModel: mainViewModel), title: mainViewModel.title)
        })
    }
    
    func makeInitialViewControllers() -> [UIViewController] {
        [makeMainView(), makeTemplatesListView()]
    }
}
