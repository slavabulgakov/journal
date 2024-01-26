final class KeyboardListItem: Identifiable, Equatable {
    let id: Int
    var keyboard: Field.Keyboard
    var name: String { keyboard.name }
    
    init(keyboard: Field.Keyboard, id: Int) {
        self.keyboard = keyboard
        self.id = id
    }
    
    static func == (lhs: KeyboardListItem, rhs: KeyboardListItem) -> Bool {
        lhs.id == rhs.id && lhs.keyboard == rhs.keyboard
    }
}
