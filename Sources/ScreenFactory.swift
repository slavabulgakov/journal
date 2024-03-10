import CoreData
import UIKit
import SwiftUI
import Combine

@MainActor
final class ScreenFactory {
    private let coreData: CoreData
    private var context: NSManagedObjectContext { coreData.viewContext }

    init(coreData: CoreData) {
        self.coreData = coreData
    }

    func makeTemplatesListView() -> UIViewController {
        withPresenter(make: { presenter in
            let templatesListViewModel = TemplatesListViewModel(
                context: context,
                showNotes: { showNotesModel in
                    presenter.show(self.makeNotesView(showNotesModel.entity, shouldCreateNewNote: showNotesModel.shouldCreateNewNote))
                }, editTemplate: { templateListItem in
                    presenter.presentPicker { onEdited in
                        self.makeTemplateView(templateListItem, onEdited: onEdited)
                    }
                })
            return UIHostingController(rootView: ListView(viewModel: templatesListViewModel), title: templatesListViewModel.title)
        })
    }

    func makeNotesView(_ template: Template, shouldCreateNewNote: Bool) -> UIViewController {
        withPresenter(make: { presenter in
            let notesViewModel = NotesListViewModel(
                coreData: coreData,
                template: template,
                shouldCreateNewNote: shouldCreateNewNote,
                show: { note in
                    presenter.show(self.makeEditNoteView(note))
                },
                addNewNote: {
                    presenter.presentPicker(make: { onAdded in
                        self.makeAddNoteView(template, onAdded: onAdded)
                    })
                },
                back: { presenter.back() }
            )
            return UIHostingController(rootView: ListView(viewModel: notesViewModel), title: notesViewModel.title)
        })
    }
    
    func makeEditNoteView(_ note: Note) -> UIViewController {
        withPresenter { presenter in
            let noteViewModel = EditNoteViewModel(coreData: coreData, note: note, addActionLink: {
                presenter.presentPicker { onAdded in
                    self.makeActionLinkView(nil, isEditMode: false, onAdded: onAdded)
                }
            }, showFile: { url in
                presenter.present(self.makeQuickLookPreviewController(url: url))
            })
            return UIHostingController(rootView: NoteView(viewModel: noteViewModel), title: noteViewModel.title)
        }
    }
    
    func makeAddNoteView(_ template: Template, onAdded: @escaping (Note) -> Void) -> UIViewController {
        withPresenter { presenter in
            let noteViewModel = AddNoteViewModel(coreData: coreData, template: template, onAdded: onAdded, dismiss: { presenter.dismiss(completion: $0) }, addActionLink: {
                presenter.presentPicker { onAdded in
                    self.makeActionLinkView(nil, isEditMode: false, onAdded: onAdded)
                }
            })
            return UIHostingController(rootView: NoteView(viewModel: noteViewModel), title: noteViewModel.title)
        }
    }

    func makeTemplateView(_ templateListItem: TemplateListItem?, onEdited: @escaping (Template) -> Void) -> UIViewController {
        withPresenter { presenter in
            let templateViewModel = TemplateViewModel(
                coreData: coreData,
                entity: templateListItem?.entity,
                onEdited: onEdited,
                back: { presenter.dismiss(completion: $0) },
                addActionLink: {
                    presenter.presentPicker { onAdded in
                        self.makeActionLinkView(nil, isEditMode: false, onAdded: onAdded)
                    }
                }
            )
            return UIHostingController(rootView: TemplateView(viewModel: templateViewModel), title: templateViewModel.title)
        }
    }

    func makeActionLinksView() -> UIViewController {
        withPresenter { presenter in
            let viewModel = ActionLinksListViewModel(context: context, show: { entity in
                presenter.show(self.makeActionLinkView(entity, isEditMode: true, onAdded: { _ in }))
            }, add: {
                presenter.presentPicker(make: { onAdded in
                    self.makeActionLinkView(nil, isEditMode: false, onAdded: onAdded)
                })
            })
            return UIHostingController(rootView: ListView(viewModel: viewModel), title: viewModel.title)
        }
    }

    func makeActionLinkView(_ item: ActionLinksListItem?, isEditMode: Bool, onAdded: @escaping (ActionLinksListItem) -> Void) -> UIViewController {
        withPresenter { presenter in
            let viewModel = ActionLinkViewModel(coreData: coreData, item: item, isEditMode: isEditMode, selectScheme: {
                presenter.presentPicker(make: { self.makeSchemesListView(selectScheme: $0) })
            }, editScheme: { schemeListItem in
                presenter.presentPicker(make: { back in
                    self.makeSchemeView(schemeListItem, back: { back(()) })
                })
            }, dismiss: { presenter.dismiss(completion: $0) }, onAdded: onAdded)
            let actionLinkView = ActionLinkView(viewModel: viewModel)
            return UIHostingController(rootView: actionLinkView, title: viewModel.title)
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
                ("Folders", { presenter.show(self.makeTemplatesListView()) }),
                ("Action Links", { presenter.show(self.makeActionLinksView()) }),
                ("Schemes", { presenter.show(self.makeSchemesListView(selectScheme: nil)) })
            ]
            for (id, item) in items.enumerated() {
                mainViewModel.add(id: id, title: item.title, show: item.show)
            }
            return UIHostingController(rootView: MainListView(viewModel: mainViewModel), title: mainViewModel.title)
        })
    }
    
    func makeInitialViewController() -> UIViewController {
        let viewControllers = [makeMainView(), makeTemplatesListView()]
        let nc = UINavigationController()
        nc.setViewControllers(viewControllers, animated: false)
        return nc
    }
    
    func makeQuickLookPreviewController(url: URL) -> UIViewController {
        QuickLookPreviewController(url: url)
    }
    
    func makeDebugPanel() -> UIViewController {
        withPresenter { presenter in
            let viewModel = DebugPanelViewModel(coreData, dismiss: { presenter.dismiss() }, showDebugDuplication: {
                presenter.show(self.makeDebugDuplicationView())
            })
            let nc = UINavigationController()
            nc.setViewControllers([UIHostingController(rootView: DebugPanelView(viewModel: viewModel))], animated: false)
            return nc
        }
    }
    
    func makeDebugDuplicationView() -> UIViewController {
        UIHostingController(rootView: DebugDuplicationView(viewModel: DebugDuplicationViewModel(coreData.viewContext)))
    }
}
