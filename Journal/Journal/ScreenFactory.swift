import CoreData
import UIKit
import SwiftUI

final class ScreenFactory {
    let context: NSManagedObjectContext
    var show: ((UIViewController) -> Void)?
    var back: (() -> Void)?

    init(context: NSManagedObjectContext) {
        self.context = context
    }

    func makeTemplatesView() -> UIViewController {
        let templatesViewModel = TemplatesListViewModel(context: context, show: { templateViewModel in
            self.show?(self.makeNotesView(templateViewModel: templateViewModel))
        }, showTemplate: { templateViewModel in
            self.show?(self.makeTemplateView(templateViewModel: templateViewModel))
        })
        return UIHostingController(rootView: ListView(viewModel: templatesViewModel))
    }

    func makeNoteView(noteViewModel: NoteViewModel) -> UIViewController {
        UIHostingController(rootView: NoteView(viewModel: noteViewModel))
    }

    func makeNotesView(templateViewModel: TemplateViewModel) -> UIViewController {
        let notesViewModel = NotesListViewModel(context: context, templateViewModel: templateViewModel, show: { noteViewModel in
            self.show?(self.makeNoteView(noteViewModel: noteViewModel))
        })
        return UIHostingController(rootView: ListView(viewModel: notesViewModel))
    }

    func makeTemplateView(templateViewModel: TemplateViewModel) -> UIViewController {
        UIHostingController(rootView: TemplateView(viewModel: templateViewModel))
    }

    func makeFieldsView() -> UIViewController {
        let viewModel = CustomFieldsListViewModel(context: context, show: { viewModel in
            self.show?(self.makeCustomFieldView(viewModel: viewModel))
        })
        return UIHostingController(rootView: ListView(viewModel: viewModel))
    }

    func makeCustomFieldView(viewModel: CustomFieldViewModel) -> UIViewController {
        viewModel.showSchemes = {
            self.show?(self.makeSchemesView(selectItem: viewModel.add))
        }
        viewModel.onSave = {
            self.back?()
        }
        return UIHostingController(rootView: EditCustomFieldView(viewModel: viewModel))
    }

    func makeSchemesView(selectItem: @escaping (SchemeViewModel) -> Void) -> UIViewController {
        let viewModel = SchemesListViewModel(context: context, showItem: { viewModel in
            self.show?(self.makeSchemeView(viewModel: viewModel))
        }, selectItem: {
            selectItem($0)
            self.back?()
        })
        return UIHostingController(rootView: ListView(viewModel: viewModel))
    }

    func makeSchemeView(viewModel: SchemeViewModel) -> UIViewController {
        UIHostingController(rootView: SchemeView(viewModel: viewModel))
    }

    func makeMainView() -> UIViewController {
        let mainViewModel = MainListViewModel()
        mainViewModel.add(id: 0, title: "Templates", show: {
            self.show?(self.makeTemplatesView())
        })
        mainViewModel.add(id: 1, title: "Fields") {
            self.show?(self.makeFieldsView())
        }
        return UIHostingController(rootView: ListView(viewModel: mainViewModel))
    }
}
