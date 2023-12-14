import SwiftUI
import CoreData
import Combine

final class DebugDuplicationViewModel: BaseViewModel {
    @Published var dataSource: DataSource<CustomFieldEntity, DebugCustomFieldsListItem>
    let context: NSManagedObjectContext
    var items: [DebugCustomFieldsListItem] { dataSource.items }
    private var cancellables = [AnyCancellable]()
    private var colors: [String: Color]
    
    init(_ context: NSManagedObjectContext) {
        self.context = context
        var colors = [String: Color]()
        self.colors = colors
        dataSource = DataSource(context: context, fetchRequest: CustomFieldEntity.sortedFetchRequest, map: { field in
            var title = AttributedString(field.name + ": ")
            for scheme in field.schemes.map(\.name).sorted() {
                var attributedText = AttributedString(scheme)
                var color = colors[scheme]
                if color == nil {
                    let allColors: [Color] = [
                        .black,
                        .blue,
                        .brown,
                        .cyan,
                        .gray,
                        .green,
                        .indigo,
                        .mint,
                        .orange,
                        .pink,
                        .purple,
                        .red,
                        .teal,
                        .yellow
                    ]
                    let selectedColor = allColors[scheme.hash % allColors.count]
                    colors[scheme] = selectedColor
                    color = selectedColor
                }
                attributedText.foregroundColor = color
                title.append(attributedText)
                title.append(AttributedString(", "))
            }
            title.append(AttributedString(" | c: \(field.schemes.count)"))
            return DebugCustomFieldsListItem(title: title)
        })
        super.init()
        dataSource.objectWillChange.sink { _ in
            self.objectWillChange.send()
        }.store(in: &cancellables)
    }
    
    func fetch() {
        run {
            try dataSource.fetch()
        }
    }
    
    func add() {
        var schemes = [SchemeEntity]()
        var fields = [CustomFieldEntity]()
        let max = 30
        for index in 0 ..< max {
            let name = index < 10 ? "0\(index)" : "\(index)"
            let scheme = SchemeEntity.insert(into: context)
            scheme.change(name: name, url: name)
            schemes.append(scheme)
            
            let field = CustomFieldEntity.insert(into: context)
            field.name = name
            fields.append(field)
        }
        for field in fields {
            schemes.shuffled().prefix(5).forEach(field.insert)
        }
        if context.hasChanges {
            run {
                try context.save()
            }
        }
    }
}
