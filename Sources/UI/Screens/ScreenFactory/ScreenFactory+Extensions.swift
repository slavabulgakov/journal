import SwiftUI

extension ScreenFactory {
    func makeTrashView(coordinator: TrashViewCoordinator & SearchViewCoordinator) -> UIViewController {
        let viewModel = serviceLocator.make(factory: TrashViewModel.init, parameters: coordinator)
        let listView = ListView<TrashViewModel, TrashListItemView>(viewModel: viewModel)
        let factory = SearchTrashNotesFetchRequestFactory()
        return makeHostingControllerWithSearchBar(listView, title: viewModel.title, factory: factory, coordinator: coordinator)
    }

    func makeFolderView(_ folder: Folder?, coordinator: FolderSettingsViewCoordinator) -> UIViewController {
        let viewModel = serviceLocator.make(factory: FolderSettingsViewModel.init, parameters: coordinator, folder)
        let view = FolderSettingsView(viewModel: viewModel)
        return UIHostingController(rootView: view, title: viewModel.folderName)
    }

    func makeActionLinksView(coordinator: ActionLinksListViewCoordinator) -> UIViewController {
        let viewModel = serviceLocator.make(factory: ActionLinksListViewModel.init, parameters: coordinator)
        let view = ListView<ActionLinksListViewModel, ActionLinkListItemView>(viewModel: viewModel)
            .withAddToolbarButton(onTap: viewModel.add)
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

    func makeTransformConfigView(
        transformConfig: [String: ActionLink.VariableTransforms],
        coordinator: TransformConfigViewCoordinator,
        onTransformConfigChange: @escaping ([String: ActionLink.VariableTransforms]) -> Void
    ) -> UIViewController {
        let viewModel = TransformConfigViewModel(
            coordinator: coordinator,
            transformConfig: transformConfig,
            onTransformConfigChange: onTransformConfigChange
        )
        let view = TransformConfigView(viewModel: viewModel)
        return UIHostingController(rootView: view, title: "Transforms")
    }

    func makeTransformView(
        transform: ActionLink.Transform?,
        transforms: [ActionLink.Transform],
        coordinator: TransformViewCoordinator
    ) -> UIViewController {
        let viewModel = TransformViewModel(transform, transforms: transforms, coordinator: coordinator)
        let view = TransformView(viewModel: viewModel)
        return UIHostingController(rootView: view, title: "Transforms")
    }

    func makeEditNoteView(_ note: Note, coordinator: NoteViewCoordinatorProtocol) -> UIViewController {
        let strategy = serviceLocator.make(factory: NoteViewModel.OpenNoteStrategy.init, parameters: note, coordinator)
        let noteViewModel = NoteViewModel(strategy)
        let view = NoteView(viewModel: noteViewModel)
        return UIHostingController(rootView: view)
    }

    func makeAddNoteView(_ folder: Folder?, coordinator: NoteViewCoordinator) -> UIViewController {
        let strategy = serviceLocator.make(factory: NoteViewModel.AddNoteStrategy.init, parameters: folder, coordinator)
        let noteViewModel = NoteViewModel(strategy)
        let view = NoteView(viewModel: noteViewModel)
        return UIHostingController(rootView: view)
    }

    func makeFolderPickerView(coordinator: FolderPickerViewCoordinator) -> UIViewController {
        let view = serviceLocator.make(factory: FolderPickerView.init, parameters: coordinator)
        return UIHostingController(rootView: view)
    }

    func makeFolderTemplatePickerNotesListView(_ content: UnderlyingNotesListViewModel.Content, coordinator: FolderTemplatePickerCoordinator) -> UIViewController {
        let view = serviceLocator.make(factory: FolderTemplatePicker.NotesListView.init, parameters: content, coordinator)
        let factory = makeSearchNotesFetchRequestFactory(by: content)
        return makeHostingControllerWithSearchBar(view, title: content.description, factory: factory, coordinator: coordinator)
    }

    func makeNotesListView(_ content: UnderlyingNotesListViewModel.Content, coordinator: NotesListViewCoordinatorProtocol & SearchViewCoordinator) -> UIViewController {
        let listView = serviceLocator.make(factory: NotesListView.init, parameters: content, coordinator)
        let factory = makeSearchNotesFetchRequestFactory(by: content)
        return makeHostingControllerWithSearchBar(listView, title: content.description, factory: factory, coordinator: coordinator)
    }

    func makeFolderTemplatePickerFoldersListView(coordinator: FolderTemplatePickerCoordinator & SearchViewCoordinator) -> UIViewController {
        let listView = serviceLocator.make(factory: FolderTemplatePicker.FoldersListView.init, parameters: coordinator)
        return makeHostingControllerWithSearchBar(listView, title: "Folders", factory: SearchAllNotesFetchRequestFactory(), coordinator: coordinator)
    }
}
