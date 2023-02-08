import UIKit
import CoreData
import SwiftUI

@main
class AppDelegate: UIResponder, UIApplicationDelegate {
    var window: UIWindow?

    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        window = UIWindow()
        let mainViewModel = MainViewModel()
        let nv = UINavigationController(rootViewController: UIHostingController(rootView: MainView(viewModel: mainViewModel)))
        let templatesViewModel = TemplatesViewModel(context: self.persistentContainer.viewContext)
        mainViewModel.add(title: "Templates") {
            let vc = UIHostingController(rootView: TemplatesView(viewModel: templatesViewModel))
            nv.show(vc, sender: nil)
        }
        mainViewModel.add(title: "Fields") {
            let viewModel = FieldsViewModel(context: self.persistentContainer.viewContext)
            let vc = UIHostingController(rootView: FieldsView(viewModel: viewModel))
            nv.show(vc, sender: nil)
        }
        window?.rootViewController = nv
        templatesViewModel.show = { templateViewModel in
            let notesViewModel = NotesViewModel(context: self.persistentContainer.viewContext, templateViewModel: templateViewModel)
            notesViewModel.show = { noteViewModel in
                let vc = UIHostingController(rootView: NoteView(viewModel: noteViewModel))
                nv.show(vc, sender: nil)
            }
            let vc = UIHostingController(rootView: NotesView(viewModel: notesViewModel))
            nv.show(vc, sender: nil)
        }
        templatesViewModel.showTemplate = { templateViewModel in
            let vc = UIHostingController(rootView: TemplateView(viewModel: templateViewModel))
            nv.show(vc, sender: nil)
        }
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

