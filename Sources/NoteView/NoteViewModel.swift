protocol NoteViewModel: BaseViewModel {
    var isEditMode: Bool { get }
    var title: String { get set }
    var fields: [EditFieldViewModel] { get }
    var viewFields: [ViewField] { get }
    var navigationBarBackButtonHidden: Bool { get }
    func add()
    func save()
    func edit()
    func cancel()
    func loadFields()
    func fulfillFields()
}
