import CoreData
import UIKit
import SwiftUI

final class ScreenFactory {
    let context: NSManagedObjectContext
    var show: ((UIViewController) -> Void)?

    init(context: NSManagedObjectContext) {
        self.context = context
    }

    func makeTemplatesView() -> UIViewController {
        let templatesViewModel = TemplatesViewModel(context: context)
        templatesViewModel.show = { templateViewModel in
            self.show?(self.makeNotesView(templateViewModel: templateViewModel))
        }
        templatesViewModel.showTemplate = { templateViewModel in
            self.show?(self.makeTemplateView(templateViewModel: templateViewModel))
        }
        return UIHostingController(rootView: TemplatesView(viewModel: templatesViewModel))
    }

    func makeNoteView(noteViewModel: NoteViewModel) -> UIViewController {
        UIHostingController(rootView: NoteView(viewModel: noteViewModel))
    }

    func makeNotesView(templateViewModel: TemplateViewModel) -> UIViewController {
        let notesViewModel = NotesViewModel(context: context, templateViewModel: templateViewModel)
        notesViewModel.show = { noteViewModel in
            self.show?(self.makeNoteView(noteViewModel: noteViewModel))
        }
        return UIHostingController(rootView: NotesView(viewModel: notesViewModel))
    }

    func makeTemplateView(templateViewModel: TemplateViewModel) -> UIViewController {
        UIHostingController(rootView: TemplateView(viewModel: templateViewModel))
    }

    func makeFieldsView() -> UIViewController {
        UIHostingController(rootView: CustomFieldsView(viewModel: CustomFieldsViewModel(context: context, show: { viewModel in
            self.show?(self.makeCustomFieldView(viewModel: viewModel))
        })))
    }

    func makeCustomFieldView(viewModel: CustomFieldViewModel) -> UIViewController {
        UIHostingController(rootView: EditCustomFieldView(viewModel: viewModel))
    }

    func makeMainView() -> UIViewController {
        let mainViewModel = MainViewModel()
        mainViewModel.add(title: "Templates", show: {
            self.show?(self.makeTemplatesView())
        })
        mainViewModel.add(title: "Fields") {
            self.show?(self.makeFieldsView())
        }
        return UIHostingController(rootView: MainView(viewModel: mainViewModel))
    }
}
