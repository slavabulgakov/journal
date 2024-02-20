import SwiftUI
import CoreData
import Combine

final class DebugDuplicationViewModel: BaseViewModel {
    @Published var dataSource: DataSource<ActionLink, DebugActionLinksListItem>
    let context: NSManagedObjectContext
    var items: [DebugActionLinksListItem] { dataSource.items }
    private var cancellables = [AnyCancellable]()
    private var colors: [String: Color]
    private static let allColors: [Color] = [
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
    
    init(_ context: NSManagedObjectContext) {
        self.context = context
        var colors = [String: Color]()
        self.colors = colors
        dataSource = DataSource(context: context, fetchRequest: ActionLink.makeSortedUndeletedFetchRequest(), map: { actionLink in
            var title = AttributedString("\(actionLink.schemes.count) | \(actionLink.name): ")
            for scheme in actionLink.schemes.map(\.name).sorted() {
                var attributedText = AttributedString(scheme)
                var color = colors[scheme]
                if color == nil {
                    let index = abs(scheme.hash % Self.allColors.count)
                    let selectedColor = Self.allColors[index]
                    colors[scheme] = selectedColor
                    color = selectedColor
                }
                attributedText.foregroundColor = color
                title.append(attributedText)
                title.append(AttributedString(", "))
            }
            return DebugActionLinksListItem(title: title)
        })
        super.init()
        dataSource.objectWillChange.sink { [objectWillChange] _ in
            objectWillChange.send()
        }.store(in: &cancellables)
    }
    
    func fetch() {
        run {
            try dataSource.fetch()
        }
    }
    
    func generate() {
        var schemes = [Scheme]()
        var actionLinks = [ActionLink]()
        let max = 20
        let count = "\(max)".count
        for index in 0 ..< max {
            let zeros = (0 ..< (count - "\(index)".count)).map({ _ in "0" }).joined()
            let name = "\(zeros)\(index)"
            let scheme = Scheme.insert(into: context)
            scheme.change(name: name, url: name)
            schemes.append(scheme)
            
            let actionLink = ActionLink.insert(into: context)
            actionLink.name = name
            actionLinks.append(actionLink)
        }
        for actionLink in actionLinks {
            schemes.shuffled().prefix(5).forEach(actionLink.insert)
        }
        if context.hasChanges {
            run {
                try context.save()
            }
        }
    }
}
