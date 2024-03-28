@MainActor
protocol NoteViewModel: BaseViewModel {
    var isEditMode: Bool { get }
    var title: String { get set }
    var editFields: [EditFieldViewModel] { get }
    var fields: [FieldViewModel] { get }
    var navigationBarBackButtonHidden: Bool { get }
    func add()
    func save()
    func edit()
    func cancel()
    func loadFields()
    func loadEditFields()
}
