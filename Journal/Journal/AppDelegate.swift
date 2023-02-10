import UIKit
import CoreData
import SwiftUI

final class Factory {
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
            let vc = UIHostingController(rootView: TemplateView(viewModel: templateViewModel))
            self.show?(vc)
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
        return UIHostingController(rootView: TemplateView(viewModel: templateViewModel))
    }

    func makeFields() -> UIViewController {
        let viewModel = FieldsViewModel(context: context)
        return UIHostingController(rootView: FieldsView(viewModel: viewModel))
    }

    func makeMainView() -> UIViewController {
        let mainViewModel = MainViewModel()
        mainViewModel.add(title: "Templates", show: {
            self.show?(self.makeTemplatesView())
        })
        mainViewModel.add(title: "Fields") {
            self.show?(self.makeFields())
        }
        return UIHostingController(rootView: MainView(viewModel: mainViewModel))
    }
}

@main
class AppDelegate: UIResponder, UIApplicationDelegate {
    var window: UIWindow?

    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        window = UIWindow()
        var factory = Factory(context: persistentContainer.viewContext)
        let nc = UINavigationController(rootViewController: factory.makeMainView())
        factory.show = { nc.show($0, sender: nil) }
        window?.rootViewController = nc
        window?.makeKeyAndVisible()
        return true
    }

    // MARK: - Core Data stack

    lazy var persistentContainer: NSPersistentCloudKitContainer = {
        /*
         The persistent container for the application. This implementation
         creates and returns a container, having loaded the store for the
         application to it. This property is optional since there are legitimate
         error conditions that could cause the creation of the store to fail.
        */
        let container = NSPersistentCloudKitContainer(name: "Journal")
        container.loadPersistentStores(completionHandler: { (storeDescription, error) in
            if let error = error as NSError? {
                // Replace this implementation with code to handle the error appropriately.
                // fatalError() causes the application to generate a crash log and terminate. You should not use this function in a shipping application, although it may be useful during development.
                 
                /*
                 Typical reasons for an error here include:
                 * The parent directory does not exist, cannot be created, or disallows writing.
                 * The persistent store is not accessible, due to permissions or data protection when the device is locked.
                 * The device is out of space.
                 * The store could not be migrated to the current model version.
                 Check the error message to determine what the actual problem was.
                 */
                fatalError("Unresolved error \(error), \(error.userInfo)")
            }
        })
        return container
    }()

    // MARK: - Core Data Saving support

    func saveContext () {
        let context = persistentContainer.viewContext
        if context.hasChanges {
            do {
                try context.save()
            } catch {
                // Replace this implementation with code to handle the error appropriately.
                // fatalError() causes the application to generate a crash log and terminate. You should not use this function in a shipping application, although it may be useful during development.
                let nserror = error as NSError
                fatalError("Unresolved error \(nserror), \(nserror.userInfo)")
            }
        }
    }

}

