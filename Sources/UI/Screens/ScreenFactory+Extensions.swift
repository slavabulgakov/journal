import SwiftUI

extension ScreenFactory {
    func makeTrashView(coordinator: TrashViewCoordinator & SearchViewCoordinator) -> UIViewController {
        let viewModel = serviceLocator.make(factory: TrashViewModel.init, parameters: coordinator)
        let listView = ListView<TrashViewModel, TrashListItemView>(viewModel: viewModel)
        let factory = SearchTrashNotesFetchRequestFactory()
        return makeHostingControllerWithSearchBar(listView, title: viewModel.title, factory: factory, coordinator: coordinator)
    }

    func makePickNotesView(coordinator: NotesListViewCoordinator) -> UIViewController {
        let strategy = NotesListViewModel.PickNoteStrategy(coordinator: coordinator)
        let notesViewModel = serviceLocator.make(factory: NotesListViewModel.init, parameters: coordinator, strategy)
        let view = ListView<NotesListViewModel, NoteListItemView>(viewModel: notesViewModel)
            .toolbar(content: {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Add", action: notesViewModel.add)
                }
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel", action: notesViewModel.cancel)
                }
            })
        return UIHostingController(rootView: view, title: notesViewModel.title)
    }

    func makeFieldPickerView(data: Data, coordinator: FieldPickerViewCoordinator) -> UIViewController {
        let view = FieldPickerView(data: data, coordinator: coordinator)
        return UIHostingController(rootView: view, title: "FieldPickerView")
    }

    func makeDataExtractorView(actionLink: ActionLink, text: String, coordinator: DataExtractorViewCoordinator) -> UIViewController {
        let viewModel = DataExtractorViewModel(actionLink: actionLink, coordinator: coordinator, text: text)
        let view = DataExtractorView(viewModel: viewModel)
        return UIHostingController(rootView: view, title: "DataExtractorView")
    }

    func makeFolderView(_ folder: Folder?, coordinator: FolderViewCoordinator) -> UIViewController {
        let viewModel = serviceLocator.make(factory: FolderViewModel.init, parameters: coordinator, folder)
        let view = FolderView(viewModel: viewModel)
        return UIHostingController(rootView: view, title: viewModel.folderName)
    }

    func makeActionLinksView(coordinator: ActionLinksListViewCoordinator) -> UIViewController {
        let viewModel = serviceLocator.make(factory: ActionLinksListViewModel.init, parameters: coordinator)
        let view = ListView<ActionLinksListViewModel, ActionLinkListItemView>(viewModel: viewModel)
            .withAddToolbarButton(onTap: viewModel.add)
        return UIHostingController(rootView: view, title: viewModel.title)
    }

    func makeActionLinkView(_ actionLink: ActionLink?, isEditMode: Bool, coordinator: ActionLinkViewCoordinatorProtocol) -> UIViewController {
        let viewModel = serviceLocator.make(factory: ActionLinkViewModel.init, parameters: actionLink, coordinator)
        let view = ActionLinkView(viewModel: viewModel, isEditMode: isEditMode)
        return UIHostingController(rootView: view, title: viewModel.title)
    }

    func makeSchemeView(_ scheme: ActionLink.Scheme?, schemes: [ActionLink.Scheme], coordinator: BaseModalCoordinator<[ActionLink.Scheme]>) -> UIViewController {
        let schemeViewModel = SchemeViewModel(scheme, schemes: schemes, coordinator: coordinator)
        let view = SchemeView(viewModel: schemeViewModel)
        return UIHostingController(rootView: view, title: schemeViewModel.name)
    }

    func makeMainListView(coordinator: MainListViewCoordinator) -> UIViewController {
        let mainListViewModel = MainListViewModel(coordinator: coordinator)
        return UIHostingController(rootView: MainListView(viewModel: mainListViewModel), title: mainListViewModel.title)
    }

    func makeQuickLookPreviewController(url: URL) -> UIViewController {
        QuickLookPreviewController(url: url)
    }

    func makeRegexView(regex: String?, regexes: [String], coordinator: RegexViewCoordinator) -> UIViewController {
        let viewModel = RegexViewModel(regex: regex, regexes: regexes, coordinator: coordinator)
        let view = RegexView(viewModel: viewModel)
        return UIHostingController(rootView: view, title: "Regex")
    }

    func makeTransformationsView(
        variablesTransformations: [ActionLink.VariableTransformations],
        coordinator: TransformationsViewCoordinator,
        onVariablesTransformationsChange: @escaping ([ActionLink.VariableTransformations]) -> Void
    ) -> UIViewController {
        let viewModel = TransformationsViewModel(
            coordinator: coordinator,
            variablesTransformations: variablesTransformations,
            onVariablesTransformationsChange: onVariablesTransformationsChange
        )
        let view = TransformationsView(viewModel: viewModel)
        return UIHostingController(rootView: view, title: "Transformations")
    }

    func makeTransformationView(
        transformation: ActionLink.Transformation?,
        transformations: [ActionLink.Transformation],
        coordinator: TransformationViewCoordinator
    ) -> UIViewController {
        let viewModel = TransformationViewModel(transformation, transformations: transformations, coordinator: coordinator)
        let view = TransformationView(viewModel: viewModel)
        return UIHostingController(rootView: view, title: "Transformations")
    }

    func makeFoldersListView(coordinator: FoldersListViewCoordinator & SearchViewCoordinator) -> UIViewController {
        let viewModel = serviceLocator.make(factory: FoldersListViewModel.init, parameters: coordinator)
        let listView = ListView<FoldersListViewModel, FolderListItemView>(viewModel: viewModel)
            .withAddToolbarButton(onTap: viewModel.add)
        return makeHostingControllerWithSearchBar(listView, title: viewModel.title, factory: SearchAllNotesFetchRequestFactory(), coordinator: coordinator)
    }

    func makeOpenNotesListView(_ folder: Folder?, coordinator: NotesListViewCoordinatorProtocol & SearchViewCoordinator, factory: some SearchNotesFetchRequestFactory) -> UIViewController {
        let strategy = NotesListViewModel.OpenNoteStrategy(coordinator, folder: folder)
        let notesViewModel = serviceLocator.make(factory: NotesListViewModel.init, parameters: coordinator, strategy)
        let listView = ListView<NotesListViewModel, NoteListItemView>(viewModel: notesViewModel)
            .withAddToolbarButton(onTap: notesViewModel.add)
        return makeHostingControllerWithSearchBar(listView, title: notesViewModel.title, factory: factory, coordinator: coordinator)
    }

    func makeEditNoteView(_ note: Note, coordinator: NoteViewCoordinatorProtocol) -> UIViewController {
        let strategy = serviceLocator.make(factory: NoteViewModel.OpenNoteStrategy.init, parameters: note, coordinator)
        let noteViewModel = NoteViewModel(strategy)
        let view = NoteView(viewModel: noteViewModel)
        return UIHostingController(rootView: view, title: noteViewModel.title)
    }

    func makeAddNoteView(_ folder: Folder?, coordinator: NoteViewCoordinator) -> UIViewController {
        let strategy = serviceLocator.make(factory: NoteViewModel.AddNoteStrategy.init, parameters: folder, coordinator)
        let noteViewModel = NoteViewModel(strategy)
        let view = NoteView(viewModel: noteViewModel)
        return UIHostingController(rootView: view, title: noteViewModel.title)
    }
}
